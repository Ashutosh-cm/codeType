package com.codetype;

import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import java.util.*;
import org.springframework.web.server.ResponseStatusException;
import static org.springframework.http.HttpStatus.BAD_REQUEST;

record Analytics(@NotNull UUID id, @NotNull UUID contentId, @NotNull Assessments.Mode mode,
                 int seconds, int lines, boolean ide, @PositiveOrZero double elapsed,
                 @Min(0) @Max(100000) int attempts, @Min(0) int correct,
                 @Min(0) @Max(100000) int assisted, @Min(0) int linesCompleted,
                 @Min(0) int corrected, @Min(0) @Max(100000) int deletes,
                 @Min(0) Integer progress,
                 @NotNull @Size(max=5000) List<@NotNull UUID> completed,
                 @NotNull @Size(max=3600) List<@NotNull @Valid Interval> intervals) {
    record Interval(double end, @Min(0) @Max(100000) int delta, @Min(0) int hits, @Min(0) int lines) {}

    private static void require(boolean valid) {
        if (!valid) throw new ResponseStatusException(BAD_REQUEST);
    }

    private static String normalized(Library.Content c) {
        return c.code().replace("\r\n","\n").replace('\r','\n');
    }

    void validate(Library library) {
        require(Double.isFinite(elapsed) && elapsed <= 3600 && (elapsed == 0 || elapsed >= 0.000001));
        require(attempts > 0 && correct <= attempts && corrected <= attempts-correct && (ide || assisted == 0));
        require(intervals.size() == Math.ceil(elapsed));
        int total = 0, good = 0, previousLines = 0;
        for (int i=0; i<intervals.size(); i++) {
            Interval sample = intervals.get(i);
            require(sample.end == Math.min(i+1,elapsed) && sample.hits <= sample.delta);
            if (progress == null) require(sample.lines >= previousLines && sample.lines <= linesCompleted);
            else require(sample.lines <= attempts + assisted);
            previousLines = sample.lines;
            total += sample.delta;
            good += sample.hits;
        }
        if (elapsed > 0) require(total == attempts && good == correct && previousLines == linesCompleted);

        var source = library.content(contentId);
        int consumed = correct + assisted;
        // Free editing can remove credited keys or realign previously mistyped text.
        if (progress != null) {
            int retained = attempts + assisted - deletes;
            require(mode == Assessments.Mode.PHONE && progress <= retained);
            if (seconds == 0) require(progress == retained);
            consumed = progress;
        }
        if (seconds == 0) {
            require(Set.of(0,10,25,50).contains(lines) && completed.equals(List.of(contentId)));
            String code = normalized(source);
            require(lines <= code.lines().count());
            if (lines > 0) code = String.join("\n",code.lines().limit(lines).toList());
            require(consumed == code.length() && linesCompleted == code.lines().count() && corrected == attempts-correct);
        } else {
            require(Set.of(15,30,60,120).contains(seconds) && elapsed == seconds && lines == 0);
            var pool = new LinkedHashMap<UUID,String>();
            for (var c : library.contents(source.language(),source.contentType(),"",false))
                pool.put(c.id(),normalized(c));
            var ids = new ArrayList<>(pool.keySet());
            require(ids.contains(contentId));
            Collections.rotate(ids, -ids.indexOf(contentId));
            int finished = 0;
            for (int i=0; i<completed.size(); i++) {
                UUID key = completed.get(i);
                require(key.equals(ids.get(i%ids.size())));
                String code = pool.get(key);
                consumed -= code.length();
                require(consumed >= 0);
                finished += (int)code.lines().count();
            }
            String active = pool.get(ids.get(completed.size()%ids.size()));
            require(consumed < active.length());
            require(linesCompleted == finished + active.substring(0,consumed).chars().filter(c->c=='\n').count());
        }
    }

    double speed(int count) { return elapsed == 0 ? 0 : count*12.0/elapsed; }

    Double consistency() {
        if (intervals.size()<2 || attempts==0) return null;
        double mean = speed(attempts), variance = 0, start = 0;
        for (var sample : intervals) {
            double duration = sample.end-start;
            variance += duration*Math.pow(sample.delta*12.0/duration-mean,2);
            start = sample.end;
        }
        return Math.max(0,100*(1-Math.sqrt(variance/elapsed)/mean));
    }
}
