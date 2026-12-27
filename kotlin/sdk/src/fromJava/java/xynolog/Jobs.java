package xynolog;

/** job-1 of `res-1` as the queue has it, for the Java tests: the JSON of a job, and of what is said of it. */
public final class Jobs {
    private static final String BEGUN = ",\"attempt\":1,\"holder\":\"did:web:kb.example:users:w\",\"startedAt\":\"2026-01-01T00:00:01.000Z\",\"progress\":{}";
    private static final String OVER = BEGUN + ",\"completedAt\":\"2026-01-01T00:00:09.000Z\"";

    private Jobs() {}

    /** A `mark` job that highlights, in the state `status` at `revision`. */
    public static String marking(String status, int revision) {
        return job(status, revision, "mark", "\"motivation\":\"highlighting\"");
    }

    /** A `yield` job that makes a resource, in the state `status` at `revision`. */
    public static String yielding(String status, int revision) {
        return job(status, revision, "yield", "\"yields\":\"resource\",\"title\":\"A summary\",\"storageUri\":\"file://summary.md\"");
    }

    /** What is announced of `job`. */
    public static String announcement(String job) {
        return "{\"jobId\":\"job-1\",\"job\":" + job + "}";
    }

    private static String job(String status, int revision, String jobType, String params) {
        String state = switch (status) {
            case "pending" -> "";
            case "running" -> BEGUN + ",\"heardAt\":\"2026-01-01T00:00:01.000Z\"";
            case "complete" -> OVER;
            case "failed" -> OVER + ",\"error\":\"the model refused\"";
            default -> throw new IllegalArgumentException("no job here is " + status);
        };
        return "{\"status\":\"" + status + "\",\"metadata\":{\"id\":\"job-1\",\"type\":\"" + jobType + "\",\"userId\":\"did:web:kb.example:users:u\",\"created\":\"2026-01-01T00:00:00.000Z\","
                + "\"revision\":" + revision + ",\"retryCount\":0,\"maxRetries\":1},\"params\":{\"resourceId\":\"res-1\"," + params + "}" + state + "}";
    }
}
