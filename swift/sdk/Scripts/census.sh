#!/bin/sh
set -eu
mkdir -p .build
find . -path './.build' -prune -o -name '*.swift' -type f -print > .build/census-files
while IFS= read -r file; do
  if grep -nE '@unchecked[[:space:]]+Sendable|nonisolated[[:space:]]*\(unsafe\)|@preconcurrency|swift-format-ignore' "$file"; then exit 1; fi
  case "$file" in ./Sources/*)
    if sed -E 's/ProcessInfo\.processInfo\.environment\[ServiceEnvironmentVariable\.xynologBusLog\]//g; s/self\.environment//g' "$file" | grep -nE '\.environment|getenv[[:space:]]*\('; then exit 1; fi
    if grep -nE '\b(setenv|unsetenv|putenv|environ)\b' "$file"; then exit 1; fi
    # Every wait and interval keeps the clock its caller gives, and every jitter draws from the
    # caller's random source; the system's are their default arguments alone. What must be
    # cryptographic (the PKCE verifier and state, and a fresh trace's ids, WORKER-CONTRACT T1)
    # stays the system's secure source.
    if sed -E 's/: any Clock<Duration> = ContinuousClock\(\)//g; s/: any RandomNumberGenerator & Sendable = SystemRandomNumberGenerator\(\)//g; s/var secret = SystemRandomNumberGenerator\(\)//g' "$file" | grep -nE 'ContinuousClock|SuspendingClock|SystemRandomNumberGenerator|Task\.sleep|asyncAfter|DispatchTime|Thread\.sleep'; then exit 1; fi
    if grep -nE '\.random\(|\.randomElement\(|\.shuffled?\(' "$file" | grep -v 'using:'; then exit 1; fi
    # AsyncHTTPClient keeps no deadline: each is the SDK's own wait, on the caller's clock.
    if grep -nE '\.execute\(' "$file" | grep -v 'deadline: \.distantFuture'; then exit 1; fi
    # Every task starts at the one spawn point, which keeps the executor a test binds; a function
    # that returns a task is not one starting.
    case "$file" in ./Sources/Xynolog/Transport/Spawn.swift) ;; *)
      if sed -E 's/-> Task<[^{]*\{//g' "$file" | grep -nE '(^|[^[:alnum:]_])Task(\.detached|\.immediate)?[[:space:]]*(<[^>]*>)?[[:space:]]*[({]'; then exit 1; fi;;
    esac;;
  # A test's wait is bounded by testDeadlineMs alone, which withinTestDeadline keeps.
  ./Tests/XynologTests/TestDeadline.swift) ;;
  ./Tests/*)
    if grep -nE '(^|[^[:alnum:]_])within\(' "$file"; then exit 1; fi;;
  esac
done < .build/census-files
# Every JSON text the SDK reads, received or stored, is read by readJSON (HTTP/JSONNumbers.swift). A
# reader of JSON text Foundation gives, called anywhere else, is one this table states, with why;
# one handed what JSONEncoder just wrote reads the SDK's own text, and is none. A source that no
# longer reads what it states fails as one that newly reads does.
sed -E 's/[[:space:]]*#.*//' > .build/json-readers <<'READERS'
./Sources/Xynolog/CachePersistence.swift 2 # the kept entries' texts, which keptText wrote
./Sources/Xynolog/HTTP/JSONNumbers.swift 4 # readJSON and readStreamLine, the readers, and their scan's reading of a string
./Sources/Xynolog/HTTP/Requests.swift 1 # what JSONEncoder wrote the line before
./Sources/Xynolog/Registry/Discovery.swift 1 # the version JSONEncoder wrote the line before
./Sources/Xynolog/Registry/Stored.swift 1 # each entry JSONEncoder wrote the line before
./Tests/XynologTests/BinaryCasesTests.swift 1 # a representation the SDK wrote
./Tests/XynologTests/CacheCasesTests.swift 1 # what the SDK stored, which the test holds to what it wrote
./Tests/XynologTests/CachePersistenceTests.swift 1 # what the SDK stored, which the test holds to what it wrote
./Tests/XynologTests/ConformanceCaseTests.swift 1 # Protocol's conformance cases, the test's fixtures
./Tests/XynologTests/CorpusTests.swift 2 # Protocol's corpus, the test's fixtures
./Tests/XynologTests/FidelityTests.swift 4 # the test's own text, and what it encoded
./Tests/XynologTests/Generated/TestBridge.swift 1 # what JSONEncoder wrote the line before
./Tests/XynologTests/HTTPTests.swift 1 # what the SDK sent the test's peer
./Tests/XynologTests/IdentifierTests.swift 2 # what the SDK wrote, and the test's own text
./Tests/XynologTests/IssuerTests.swift 1 # the claims of an assertion the SDK signed
./Tests/XynologTests/PersistedCasesTests.swift 3 # what the SDK stored, and what it sent the test's peer
./Tests/XynologTests/RegistryTablesTests.swift 3 # what the SDK stored, which the test holds to what it wrote
./Tests/XynologTests/ServiceTextsTests.swift 1 # what JSONEncoder wrote
./Tests/XynologTests/ShapeCasesTests.swift 1 # Protocol's schemas, the test's fixtures
./Tests/XynologTests/Spec.swift 2 # Protocol's case tables, the test's fixtures; what the SDK wrote
./Tests/XynologTests/UnionSignatureTests.swift 3 # the test's own text
./Tests/XynologTests/WireTests.swift 3 # the test's own text, and what JSONEncoder wrote of it
READERS
while IFS= read -r file; do
  reads=$(tr '\n' ' ' < "$file" | sed -E 's/[[:space:]]+/ /g; s/JSONDecoder\(\)\.decode\( ?[^(),]*, from: JSONEncoder\(\)\.encode\(//g' |
    grep -oE 'JSONDecoder\(|JSONSerialization\.jsonObject' | wc -l)
  if [ "$reads" -gt 0 ]; then echo "$file $reads"; fi
done < .build/census-files | LC_ALL=C sort > .build/json-reads
grep -q '^./Sources/Xynolog/HTTP/JSONNumbers.swift ' .build/json-reads || { echo 'the JSON census found no reader'; exit 1; }
diff -u .build/json-readers .build/json-reads
if grep -nE 'unsafeFlags|swiftLanguageMode[[:space:]]*\(|treatWarning[[:space:]]*\(' Package.swift; then exit 1; fi
swift format dump-configuration > .build/default-format.json
# The formatter owns the vocabulary; every rule must be stated.
sed -n '/"rules"/,/^  }/p' .build/default-format.json | sed -n 's/.*"\([^"]*\)" : .*/\1/p' | sort > .build/default-rules
sed -n '/"rules"/,/^  }/p' .swift-format | sed -n 's/.*"\([^"]*\)" : .*/\1/p' | sort > .build/our-rules
diff -u .build/default-rules .build/our-rules
for rule in NeverForceUnwrap NeverUseForceTry NeverUseImplicitlyUnwrappedOptionals; do
  grep -E "\"$rule\" : true" .swift-format > /dev/null
done
echo "census: concurrency, environment, clock and random source, test deadlines, JSON reads, compiler settings and format rules checked"
