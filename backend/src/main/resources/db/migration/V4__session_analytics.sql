alter table assessments add column telemetry text;

insert into practice_contents values (
 '30000000-0000-4000-8000-000000000001',
 '00000000-0000-4000-8000-000000000001',
 'Java Score Summary', 'FUNCTION', 'HARD',
 'static String summarize(int[] scores) {
    if (scores == null) {
        throw new IllegalArgumentException("Missing scores");
    }
    if (scores.length == 0) {
        return "No results";
    }
    int min = 100;
    int max = 0;
    long sum = 0;
    int passed = 0;
    int perfect = 0;
    for (int score : scores) {
        if (score < 0 || score > 100) {
            throw new IllegalArgumentException("Invalid score");
        }
        min = Math.min(min, score);
        max = Math.max(max, score);
        sum += score;
        if (score >= 60) {
            passed++;
        }
        if (score == 100) {
            perfect++;
        }
    }
    double mean = (double) sum / scores.length;
    double squares = 0;
    for (int score : scores) {
        double delta = score - mean;
        squares += delta * delta;
    }
    double variance = squares / scores.length;
    double deviation = Math.sqrt(variance);
    int failed = scores.length - passed;
    StringBuilder report = new StringBuilder();
    report.append("Count: ").append(scores.length);
    report.append(", minimum: ").append(min);
    report.append(", maximum: ").append(max);
    report.append(", range: ").append(max - min);
    report.append(", average: ").append(mean);
    report.append(", deviation: ").append(deviation);
    report.append(", passed: ").append(passed);
    report.append(", failed: ").append(failed);
    report.append(", perfect: ").append(perfect);
    if (failed == 0) {
        report.append(" (everyone passed)");
    }
    return report.toString();
}');
