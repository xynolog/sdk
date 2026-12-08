import org.gradle.jvm.application.tasks.CreateStartScripts
import org.jetbrains.kotlin.gradle.dsl.abi.ExperimentalAbiValidation
import java.io.ByteArrayOutputStream
import javax.inject.Inject
import javax.tools.ToolProvider

plugins {
    alias(libs.plugins.kotlin.jvm)
    alias(libs.plugins.kotlin.serialization)
    alias(libs.plugins.dokka.javadoc)
    jacoco
    `maven-publish`
}

kotlin {
    explicitApi()
    jvmToolchain(providers.fileContents(layout.projectDirectory.file(".java-version")).asText.get().trim().toInt())
    compilerOptions {
        // An unchecked cast is a warning, so it is an error here, and only a
        // @Suppress could let one through: the census holds those at none.
        allWarningsAsErrors = true
    }
    // The dump holds the API written by hand: what the generator writes is
    // the spec's, marked Generated, and a change to the spec changes it. A
    // filter of an annotation leaves out its class alone, so the classes
    // within the generated types' (their builders, their members, and the
    // serialization plugin's companions and serializers) are left out by
    // name: no class written by hand in those packages has one within it.
    @OptIn(ExperimentalAbiValidation::class)
    abiValidation {
        filters {
            exclude {
                byNames.addAll("xynolog.types.*.**", "xynolog.identifiers.*.**")
                annotatedWith.add("xynolog.Generated")
            }
        }
    }
}

tasks.withType<JavaCompile>().configureEach {
    options.compilerArgs.addAll(listOf("-Xlint:all", "-Werror"))
}

dependencyLocking {
    lockAllConfigurations()
}
// The Kotlin plugin's own tools (its compiler, its build tools, its compiler
// plugins) are the versions the plugin's version fixes. Locked as well, they
// were left behind when Dependabot moved the plugin, and the build refused
// the new plugin's compiler.
configurations.matching { it.name.startsWith("kotlin") }.configureEach {
    resolutionStrategy.deactivateDependencyLocking()
}

// The SDK's protocol types and the code of the spec's tables, which the
// repository's generator (codegen/) writes from protocol/specs/src and
// make check-generated holds to what it writes: compiled with the SDK's own
// sources.
kotlin.sourceSets.named("main") {
    kotlin.srcDir("src/generated/kotlin")
}

// The SDK as a Java program calls it: Java alone, over the SDK's classes and
// the Kotlin tests' dependencies.
// Named so that Dokka, which names Java's source sets "java" and their own
// name ("javaTest" for test), names this one apart from them.
val fromJava: SourceSet = sourceSets.create("fromJava") {
    compileClasspath += sourceSets.main.get().output
    runtimeClasspath += sourceSets.main.get().output
}
kotlin.sourceSets.named("fromJava") {
    kotlin.setSrcDirs(emptyList<File>())
}
configurations.named(fromJava.implementationConfigurationName) { extendsFrom(configurations.testImplementation.get()) }
configurations.named(fromJava.runtimeOnlyConfigurationName) { extendsFrom(configurations.testRuntimeOnly.get()) }

dependencies {
    // The public API takes and returns their types (JsonObject, KSerializer,
    // StateFlow, FlowCollector, OkHttpClient: api/sdk.api), so a consumer
    // compiles against them.
    api(libs.kotlinx.serialization.json)
    api(libs.kotlinx.coroutines.core)
    api(libs.okhttp)
    implementation(libs.kotlinx.coroutines.jdk9)
    // OpenTelemetry's API alone: what is exported, and where, is the application's.
    implementation(platform(libs.opentelemetry.bom))
    implementation(libs.opentelemetry.api)
    testImplementation(libs.kotlinx.coroutines.test)
    testImplementation(libs.opentelemetry.sdk)
    testImplementation(platform(libs.junit.bom))
    testImplementation(libs.junit.jupiter)
    testRuntimeOnly(libs.junit.platform.launcher)
}

tasks.withType<Test>().configureEach {
    useJUnitPlatform()
    // The sign-in store calls flock through the foreign-function API, as an application that uses it enables.
    jvmArgs("--enable-native-access=ALL-UNNAMED")
    // A failure says what failed, where CI shows only the log.
    testLogging {
        exceptionFormat = org.gradle.api.tasks.testing.logging.TestExceptionFormat.FULL
    }
}

val javaTestRun = tasks.register<Test>("javaTest") {
    description = "Runs the Java tests: the SDK as a Java program calls it."
    group = LifecycleBasePlugin.VERIFICATION_GROUP
    testClassesDirs = fromJava.output.classesDirs
    classpath = fromJava.runtimeClasspath
}

jacoco {
    toolVersion = libs.versions.jacoco.get()
}

// What runs is measured: the SDK's own code.
tasks.jacocoTestReport {
    // The tasks themselves: given as providers they are read as their outputs, every file of them.
    executionData(tasks.test.get(), javaTestRun.get())
    reports {
        xml.required = true
    }
}

/**
 * What the sources may not say. `@Suppress` (Kotlin) and `@SuppressWarnings`
 * (Java) appear nowhere: every warning is an error, so a suppression is the
 * one way an unchecked cast gets in. The SDK reads no environment variable
 * but the bus log's, `XYNOLOG_BUS_LOG`. The Java tests are Java.
 *
 * Every wait the SDK makes, every interval it measures and every jitter it
 * draws keeps the context, clock and random source its caller gives
 * (protocol/specs/src/client/clock-cases.json): the system's are a maker's
 * defaults and nothing else. So the SDK, its testing module too, reads no
 * monotonic clock but a given `TimeSource`, sleeps no thread, hands no
 * request's deadline to the JDK's timer, and names the default dispatcher,
 * the monotonic time source and the default random source only as a
 * parameter's default. The wall clock, which a token's expiry is read
 * against, the sign-in store's `Dispatchers.IO` and file lock, and the
 * cryptographic randomness of a secret are no waits it keeps.
 *
 * The rows of protocol/specs/src/client/timing.json a caller may set have one
 * value each, the default record's, and the library makes neither record,
 * `ClientTiming` nor `TransportTiming`: each request reads the record its
 * caller passed, so what a caller states is never lost to one the library
 * made. Its testing module takes them from its caller too, as the client it
 * builds on does.
 *
 * Every JSON text the SDK reads, received or stored, is read by `jsonOf`
 * (xynolog/types/Wire.kt). A kotlinx reader of JSON text called anywhere else
 * under src/, the conformance drivers and the tests too, is one `jsonReaders`
 * states, with why, unless it is handed a string literal, which is text the
 * source itself holds: a table the generator wrote, or a test's own. A source
 * that no longer reads what it states fails as one that newly reads does.
 */
abstract class Census : DefaultTask() {
    @get:InputFiles
    @get:PathSensitive(PathSensitivity.RELATIVE)
    abstract val sources: ConfigurableFileTree

    @get:OutputFile
    abstract val report: RegularFileProperty

    @TaskAction
    fun census() {
        val failures = mutableListOf<String>()
        // A parameter's default, which a caller replaces: the one place the system's context, clock and random source are named.
        val defaults = Regex(""":\s*(?:CoroutineContext\s*=\s*Dispatchers\.Default|TimeSource\s*=\s*TimeSource\.Monotonic|Random\s*=\s*Random\.Default)(?=\s*[,)])""")
        val offTheCallersClock = listOf(
            Regex("""\bSystem\s*\.\s*nanoTime\b""") to "reads the monotonic clock: measure with the TimeSource it was given",
            Regex("""\bThread\s*\.\s*sleep\b""") to "sleeps its thread: wait with delay, on the context it was given",
            Regex("""\.\s*timeout\s*\(""") to "hands a request's deadline to the JDK's timer: keep it with withTimeout, on the context it was given",
            Regex("""\bDispatchers\s*\.\s*Default\b""") to "runs on the default dispatcher: run on the context it was given, which is the default only as a parameter's default",
            Regex("""\bTimeSource\s*\.\s*Monotonic\b""") to "measures on the monotonic time source: measure with the TimeSource it was given, which is that only as a parameter's default",
            Regex("""\bRandom\s*\.\s*(?:Default\b|next)""") to "draws from the default random source: draw from the Random it was given, which is that only as a parameter's default",
        )
        val defaultRecord = Regex("""(?<![\w.])(?:ClientTiming|TransportTiming)\(""")
        val read = sources.files.sorted()
        for (file in read) {
            val path = file.relativeTo(sources.dir).invariantSeparatorsPath
            val text = file.readText()
            text.lines().forEachIndexed { index, line ->
                val at = "$path:${index + 1}"
                if (Regex("""@(?:file:)?Suppress(?:Warnings)?\b""").containsMatchIn(line)) {
                    failures += "$at suppresses a warning: every warning is an error, so fix what it warns of"
                }
                if (path.startsWith("main/") || path.startsWith("generated/")) {
                    for (read in Regex("""\bgetenv\s*\(([^)]*)\)""").findAll(line)) {
                        if (read.groupValues[1].trim() != "ServiceEnvironmentVariable.XYNOLOG_BUS_LOG") {
                            failures += "$at reads the environment (${read.value}): the SDK reads XYNOLOG_BUS_LOG and nothing else, and is handed the rest by the application"
                        }
                    }
                    val said = defaults.replace(line, "")
                    for ((form, why) in offTheCallersClock) {
                        form.find(said)?.let { failures += "$at ${it.value.trim()} $why" }
                    }
                }
                if (path.startsWith("main/")) {
                    defaultRecord.find(line)?.let { failures += "$at ${it.value} makes a default timing record: take the caller's, which the library never makes" }
                }
            }
            if (path.startsWith("fromJava/") && !path.endsWith(".java")) {
                failures += "$path is in the Java tests and is not Java"
            }
        }
        val cases = "Protocol's case tables and conformance cases, the test's fixtures"
        val stored = "what the SDK stored, which the test holds to what it wrote"
        val sent = "what the SDK sent the test's peer, which the test holds to what it wrote"
        val own = "the test's own JSON text, with what it states written in"
        // Each source that reads JSON text other than through jsonOf, how many times, and why. Nothing else may.
        val jsonReaders = mapOf(
            "main/kotlin/xynolog/types/Wire.kt" to (1 to "jsonOf, the reader"),
            "main/kotlin/xynolog/bus/Required.kt" to (1 to "the required-shape table the generator wrote into the SDK"),
            "fromJava/java/xynolog/NamespacesTest.java" to (1 to own),
            "fromJava/java/xynolog/StateUnitsTest.java" to (1 to own),
            "fromJava/java/xynolog/readme/ReadmeTest.java" to (1 to own),
            "test/kotlin/xynolog/Spec.kt" to (1 to cases),
            "test/kotlin/xynolog/annotations/AnnotationIdsTest.kt" to (2 to own),
            "test/kotlin/xynolog/bus/BusTest.kt" to (5 to "$cases, and the shapes and texts its rows state"),
            "test/kotlin/xynolog/conformance/WorkerTimingTest.kt" to (1 to cases),
            "test/kotlin/xynolog/http/AuthorizationTest.kt" to (1 to stored),
            "test/kotlin/xynolog/http/BusLogTransportTest.kt" to (1 to "a bus-log line the SDK wrote"),
            "test/kotlin/xynolog/http/KeyCredentialTest.kt" to (1 to "the header and claims of an assertion the SDK signed"),
            "test/kotlin/xynolog/http/RegistryHttpTest.kt" to (2 to stored),
            "test/kotlin/xynolog/http/SessionFromKeptTest.kt" to (1 to own),
            "test/kotlin/xynolog/http/SignInTest.kt" to (2 to sent),
            "test/kotlin/xynolog/http/StreamGateway.kt" to (1 to sent),
            "test/kotlin/xynolog/identifiers/KindsTest.kt" to (1 to own),
            "test/kotlin/xynolog/jobs/ClaimsTest.kt" to (1 to cases),
            "test/kotlin/xynolog/jobs/JobTablesTest.kt" to (4 to "$cases, the values its rows state written into the test's own text"),
            "test/kotlin/xynolog/live/Knowing.kt" to (1 to own),
            "test/kotlin/xynolog/live/LiveQueriesTest.kt" to (1 to stored),
            "test/kotlin/xynolog/namespaces/FollowTest.kt" to (1 to own),
            "test/kotlin/xynolog/readme/ReadmeTest.kt" to (1 to own),
            "test/kotlin/xynolog/registry/PersistedCasesTest.kt" to (1 to stored),
            "test/kotlin/xynolog/registry/Sessions.kt" to (1 to stored),
            "test/kotlin/xynolog/registry/StoredTest.kt" to (5 to stored),
            "test/kotlin/xynolog/session/SessionCasesTest.kt" to (1 to cases),
            "test/kotlin/xynolog/storage/CacheCasesTest.kt" to (2 to stored),
            "test/kotlin/xynolog/storage/StorageTest.kt" to (2 to stored),
            "test/kotlin/xynolog/types/BinaryCasesTest.kt" to (1 to "a payload the SDK wrote"),
            "test/kotlin/xynolog/types/ClientTypesRoundTripTest.kt" to (1 to cases),
            "test/kotlin/xynolog/types/ConstantsTest.kt" to (3 to "a constant's wire value the SDK wrote, and one it is not"),
            "test/kotlin/xynolog/types/OptionalMemberTest.kt" to (2 to own),
            "test/kotlin/xynolog/types/RoundTripTest.kt" to (1 to cases),
            "test/kotlin/xynolog/types/TypesTest.kt" to (1 to own),
            "test/kotlin/xynolog/types/UnionsTest.kt" to (2 to own),
            "test/kotlin/xynolog/types/WireNumberTest.kt" to (1 to cases),
        ).mapValues { (_, stated) -> stated.first }
        val decoder = Regex("""\b(?:parseToJsonElement|decodeFromString|decodeFromStream|decodeFromSource|decodeFromBufferedSource|decodeToSequence)\b""")
        val literal = Regex("""\b(?:parseToJsonElement\(|decodeFromString\((?:[^,()"]++|\((?:[^()]++|\([^()]*+\))*+\))*+, ?)(?:"{3}[^$"]*+(?:"{1,2}[^$"]++)*+"{3}|"(?:[^"\\$]++|\\.)*+") ?,? ?\)""")
        val unsaid = Regex("""\s*(?://|\*|/\*|import )""")
        val jsonReads = read.associate { file ->
            val said = file.readLines().filterNot { unsaid.matchesAt(it, 0) }.joinToString(" ").replace(Regex("""\s+"""), " ")
            file.relativeTo(sources.dir).invariantSeparatorsPath to decoder.findAll(literal.replace(said, "")).count()
        }.filterValues { it > 0 }
        if ("main/kotlin/xynolog/types/Wire.kt" !in jsonReads) failures += "the JSON census found no reader: it reads nothing"
        for ((path, count) in jsonReads.entries - jsonReaders.entries) failures += "$path reads JSON text past jsonOf $count time(s), which the census does not state"
        for ((path, count) in jsonReaders.entries - jsonReads.entries) failures += "$path is stated to read JSON text past jsonOf $count time(s), and does not"
        if (failures.isNotEmpty()) throw GradleException("census — ${failures.size} problem(s):\n  " + failures.joinToString("\n  "))
        report.get().asFile.writeText("${read.size} files read\n")
        logger.lifecycle("census: ${read.size} files under src/, none suppressing a warning, and the SDK reading no environment variable but XYNOLOG_BUS_LOG, keeping no time but its caller's, making no timing record of its own, and reading JSON text through jsonOf alone")
    }
}

val census = tasks.register<Census>("census") {
    description = "Holds the sources to what they may not say."
    group = LifecycleBasePlugin.VERIFICATION_GROUP
    sources.from(layout.projectDirectory.dir("src"))
    report = layout.buildDirectory.file("census.txt")
}

/**
 * Programs that must not compile against the SDK: each Kotlin file under
 * src/refusals/kotlin and each Java file under src/refusals/java. A refusal's
 * first line is `// refused: <text>`, and the compiler must refuse it with a
 * message holding that text: a program refused for another reason proves
 * nothing.
 */
abstract class Refusals : DefaultTask() {
    @get:InputFiles
    @get:PathSensitive(PathSensitivity.RELATIVE)
    abstract val refusals: ConfigurableFileTree

    @get:Classpath
    abstract val against: ConfigurableFileCollection

    @get:Classpath
    abstract val compiler: ConfigurableFileCollection

    @get:OutputDirectory
    abstract val scratch: DirectoryProperty

    @get:Inject
    abstract val exec: ExecOperations

    @TaskAction
    fun refuse() {
        // An entry that does not exist (the classes of an SDK with none yet)
        // is a warning, and every warning refuses.
        val classpath = against.filter { it.exists() }.asPath
        val failures = mutableListOf<String>()
        val programs = refusals.files.sorted()
        for (program in programs) {
            val path = program.relativeTo(refusals.dir).invariantSeparatorsPath
            val expected = Regex("""^// refused: (.+)$""").find(program.readLines().firstOrNull().orEmpty())?.groupValues?.get(1)
            if (expected == null) {
                failures += "$path does not begin with `// refused: <text>`, the message it is to be refused with"
                continue
            }
            val out = scratch.get().dir(path).asFile.apply {
                deleteRecursively()
                mkdirs()
            }
            val (refused, said) = when (program.extension) {
                "kt" -> kotlinc(program, classpath, out)
                "java" -> javac(program, classpath, out)
                else -> {
                    failures += "$path is neither Kotlin nor Java"
                    continue
                }
            }
            if (!refused) {
                failures += "$path compiles, and is to be refused with: $expected"
            } else if (!said.contains(expected)) {
                failures += "$path is refused, and not with \"$expected\":\n    ${said.trim().replace("\n", "\n    ")}"
            }
        }
        if (failures.isNotEmpty()) throw GradleException("refusals — ${failures.size} problem(s):\n  " + failures.joinToString("\n  "))
        logger.lifecycle("refusals: ${programs.size} programs, each refused with the message it states")
    }

    private fun kotlinc(program: File, classpath: String, out: File): Pair<Boolean, String> {
        val said = ByteArrayOutputStream()
        val result = exec.javaexec {
            classpath(compiler)
            mainClass = "org.jetbrains.kotlin.cli.jvm.K2JVMCompiler"
            // What the compiler's own JVM says of itself is no part of a refusal.
            jvmArgs("--enable-native-access=ALL-UNNAMED", "--sun-misc-unsafe-memory-access=allow")
            args("-no-stdlib", "-no-reflect", "-Werror", "-classpath", classpath, "-d", out.path, program.path)
            standardOutput = said
            errorOutput = said
            isIgnoreExitValue = true
        }
        return (result.exitValue != 0) to said.toString()
    }

    private fun javac(program: File, classpath: String, out: File): Pair<Boolean, String> {
        val said = ByteArrayOutputStream()
        val status = ToolProvider.getSystemJavaCompiler()
            .run(null, said, said, "-Xlint:all", "-Werror", "-classpath", classpath, "-d", out.path, program.path)
        return (status != 0) to said.toString()
    }
}

val refusals = tasks.register<Refusals>("refusals") {
    description = "Compiles each program that must not compile against the SDK, and expects its refusal."
    group = LifecycleBasePlugin.VERIFICATION_GROUP
    refusals.from(layout.projectDirectory.dir("src/refusals"))
    against.from(sourceSets.main.map { it.output }, configurations.runtimeClasspath)
    compiler.from(configurations.named("kotlinCompilerClasspath"))
    scratch = layout.buildDirectory.dir("refusals")
}

// The conformance drivers: programs the suites under protocol/conformance start
// in the SDK's place, each reaching the SDK only through what it makes public.
// installConformance lays them out as the suites find them: a start script
// each in build/conformance/bin, over the SDK and what it runs on in lib.
val conformance: SourceSet = sourceSets.create("conformance") {
    compileClasspath += sourceSets.main.get().output
    runtimeClasspath += sourceSets.main.get().output
}
configurations.named(conformance.implementationConfigurationName) { extendsFrom(configurations.implementation.get()) }
dependencies {
    // What exports the SDK's telemetry, and where, is the application's: here, the drivers'.
    conformance.implementationConfigurationName(libs.opentelemetry.sdk)
    conformance.implementationConfigurationName(libs.opentelemetry.exporter.otlp)
}
// The tests read a case's timing as the drivers do, through the drivers' own classes.
sourceSets.test {
    compileClasspath += conformance.output
    runtimeClasspath += conformance.output
}
val conformanceJar = tasks.register<Jar>("conformanceJar") {
    archiveBaseName = "xynolog-conformance"
    from(conformance.output)
}
val wireDriverScripts = tasks.register<CreateStartScripts>("wireDriverScripts") {
    applicationName = "xynolog-kotlin-wire-driver"
    mainClass = "xynolog.conformance.WireDriverKt"
    outputDir = layout.buildDirectory.dir("conformance-scripts").get().asFile
    classpath = files(conformanceJar, tasks.jar, configurations.named(conformance.runtimeClasspathConfigurationName))
}
val liveDriverScripts = tasks.register<CreateStartScripts>("liveDriverScripts") {
    applicationName = "xynolog-kotlin-live-driver"
    mainClass = "xynolog.conformance.LiveDriverKt"
    outputDir = layout.buildDirectory.dir("conformance-scripts").get().asFile
    classpath = files(conformanceJar, tasks.jar, configurations.named(conformance.runtimeClasspathConfigurationName))
}
val workerDriverScripts = tasks.register<CreateStartScripts>("workerDriverScripts") {
    applicationName = "xynolog-kotlin-worker-driver"
    mainClass = "xynolog.conformance.WorkerDriver"
    outputDir = layout.buildDirectory.dir("conformance-scripts").get().asFile
    classpath = files(conformanceJar, tasks.jar, configurations.named(conformance.runtimeClasspathConfigurationName))
}
tasks.register<Sync>("installConformance") {
    description = "Lays out the conformance drivers where the suites find them."
    group = LifecycleBasePlugin.BUILD_GROUP
    into(layout.buildDirectory.dir("conformance"))
    into("lib") {
        from(conformanceJar, tasks.jar, configurations.named(conformance.runtimeClasspathConfigurationName))
    }
    into("bin") {
        from(wireDriverScripts, liveDriverScripts, workerDriverScripts)
    }
    // JaCoCo's agent, for a run of the suites that measures the drivers (JAVA_OPTS).
    into("jacoco") {
        from(zipTree(configurations.named("jacocoAgent").map { it.singleFile })) { include("jacocoagent.jar") }
    }
}

// What the suites ran of the SDK, from what its drivers wrote as they ran with JaCoCo's agent.
tasks.register<JacocoReport>("conformanceCoverage") {
    description = "Reports what the conformance suites ran of the SDK."
    group = LifecycleBasePlugin.VERIFICATION_GROUP
    executionData(fileTree(layout.buildDirectory.dir("conformance-coverage")).include("*.exec"))
    sourceSets(sourceSets.main.get())
    reports {
        xml.required = true
    }
}

// ktlint holds every Kotlin source to one layout, the generated ones too: .editorconfig states its style.
val ktlint: Configuration by configurations.creating
dependencies {
    ktlint(libs.ktlint.cli) {
        attributes {
            attribute(Bundling.BUNDLING_ATTRIBUTE, objects.named(Bundling.EXTERNAL))
        }
    }
    constraints {
        ktlint(libs.logback.classic)
        ktlint(libs.logback.core)
    }
}
val kotlinSources = listOf("src/**/*.kt", "*.kts")
val ktlintCheck = tasks.register<JavaExec>("ktlintCheck") {
    description = "Fails on a Kotlin source that is not as ktlint lays it out."
    group = LifecycleBasePlugin.VERIFICATION_GROUP
    classpath = ktlint
    mainClass = "com.pinterest.ktlint.Main"
    args(kotlinSources)
}
tasks.register<JavaExec>("ktlintFormat") {
    description = "Lays every Kotlin source out as ktlint does."
    group = LifecycleBasePlugin.VERIFICATION_GROUP
    classpath = ktlint
    mainClass = "com.pinterest.ktlint.Main"
    args(listOf("--format") + kotlinSources)
}

tasks.check {
    dependsOn(javaTestRun, census, refusals, tasks.jacocoTestReport, ktlintCheck)
}

// The publication Maven Central takes: the jar, its sources and its Javadoc
// (Dokka's, from the KDoc), and a POM that says what the package is, under
// what licence, and where its source and issues are. The version is the
// build's, given as -Pversion (scripts/publish-other-local.sh); signing is
// the publisher's, after the build, so the build's files stay the same for
// every build of a commit.
java {
    withSourcesJar()
}
// The published API alone: the tests, the Java callers and the conformance
// drivers are no part of it.
// Dokka's generator runs while the javadoc jar is built and is never shipped;
// its jackson is held past the advisories libs.versions.toml names.
dependencies {
    "dokkaJavadocGeneratorRuntime"(platform(libs.jackson.bom))
}
dokka {
    dokkaSourceSets.configureEach {
        suppress = name != "main"
    }
}
val javadocJar = tasks.register<Jar>("javadocJar") {
    description = "Assembles the Javadoc that Dokka writes from the KDoc."
    group = LifecycleBasePlugin.BUILD_GROUP
    archiveClassifier = "javadoc"
    from(tasks.dokkaGeneratePublicationJavadoc.flatMap { it.outputDirectory })
}
tasks.withType<AbstractArchiveTask>().configureEach {
    isPreserveFileTimestamps = false
    isReproducibleFileOrder = true
}
publishing {
    publications {
        register<MavenPublication>("maven") {
            groupId = "org.xynolog"
            artifactId = "xynolog"
            from(components["java"])
            artifact(javadocJar)
            pom {
                name = "Xynolog SDK for Kotlin"
                description = "Xynolog's Kotlin SDK, for Kotlin and Java on the JVM: the protocol's types, and a client of a Xynolog knowledge base's bus."
                url = "https://github.com/xynolog/sdk"
                licenses {
                    license {
                        name = "Apache-2.0"
                        url = "https://www.apache.org/licenses/LICENSE-2.0.txt"
                        distribution = "repo"
                    }
                }
                developers {
                    developer {
                        id = "xynolog"
                        name = "Xynolog"
                        url = "https://github.com/xynolog"
                    }
                }
                scm {
                    url = "https://github.com/xynolog/sdk"
                    connection = "scm:git:https://github.com/xynolog/sdk.git"
                    developerConnection = "scm:git:ssh://git@github.com/xynolog/sdk.git"
                }
                issueManagement {
                    system = "GitHub"
                    url = "https://github.com/xynolog/sdk/issues"
                }
            }
        }
    }
    repositories {
        maven {
            name = "build"
            url = uri(layout.buildDirectory.dir("repository"))
        }
    }
}
tasks.withType<PublishToMavenRepository>().configureEach {
    val published = project.version.toString()
    doFirst {
        if (published == Project.DEFAULT_VERSION) {
            throw GradleException("publish with -Pversion=<the build's version>: python3 scripts/sdk_version.py kotlin")
        }
    }
}
