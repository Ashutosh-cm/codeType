update practice_contents
set code = regexp_replace(replace(code, chr(13), ''), '(?m)^ *(//|# |-- )[^\n]*\n', '', 'g')
where active and cast(id as varchar(36)) like 'd000000_-0000-4000-8000-00000000000_';

update practice_contents
set code = replace(code,
    '    return 0;' || chr(10) || '}',
    '
    int length = static_cast<int>(values.size());
    vector<int> finish(length);
    vector<int> minWidth(length);
    map<int, int> latest;
    latest[0] = -1;
    int shortest = length + 1;
    int compactStart = -1;
    for (int end = 0; end < length; end++) {
        int balance = values[end];
        int required = balance - target;
        if (latest.count(required)) {
            int begin = latest[required] + 1;
            int span = end - begin + 1;
            finish[end] = span;
            if (span < shortest) {
                shortest = span;
                compactStart = begin;
            }
        }
        latest[balance] = end;
    }
    if (compactStart >= 0) {
        cout << "Shortest start: " << compactStart << "\n";
        cout << "Shortest width: " << shortest << "\n";
    }

    int combined = length + 1;
    int splitAt = -1;
    int running = length + 1;
    for (int end = 0; end < length; end++) {
        int span = finish[end];
        if (span > 0) {
            int before = end - span;
            if (before >= 0 && minWidth[before] <= length) {
                int candidate = minWidth[before] + span;
                if (candidate < combined) {

                    combined = candidate;
                    splitAt = before;
                }
            }
            if (span < running) {
                running = span;
            }
        }
        minWidth[end] = running;
    }
    if (splitAt >= 0) {
        cout << "Minimum pair length: " << combined << "\n";
        cout << "Split after: " << splitAt << "\n";
    } else {
        cout << "No disjoint pair" << "\n";
    }
    vector<int> optimum(length + 1);
    vector<int> previous(length + 1);
    for (int end = 1; end < length + 1; end++) {
        optimum[end] = optimum[end - 1];
        previous[end] = end - 1;
        int span = finish[end - 1];
        if (span == 0) {
            continue;
        }
        int start = end - span;
        int take = optimum[start] + 1;
        if (take > optimum[end]) {
            optimum[end] = take;
            previous[end] = start;
        }
    }
    cout << "Maximum disjoint ranges: " << optimum[length] << "\n";

    int cursor = length;
    while (cursor > 0) {
        int prior = previous[cursor];
        if (optimum[cursor] != optimum[prior]) {
            cout << "Selected start: " << prior << "\n";
            int inclusive = cursor - 1;
            cout << "Selected end: " << inclusive << "\n";
        }
        cursor = prior;
    }
    return 0;
}')
where id = 'd0000000-0000-4000-8000-000000000000';

update practice_contents
set code = replace(code,
    '    return 0;' || chr(10) || '}',
    '
    vector<vector<int>> ways(n + 1, vector<int>(capacity + 1));
    for (int room = 0; room < capacity + 1; room++) {
        ways[0][room] = 1;
    }
    for (int i = 1; i < n + 1; i++) {
        int cost = weight[i - 1];
        for (int room = 0; room < capacity + 1; room++) {
            int options = 0;
            if (dp[i][room] == dp[i - 1][room]) {
                options += ways[i - 1][room];
            }
            if (room >= cost) {
                int candidate = dp[i - 1][room - cost] + value[i - 1];
                if (candidate == dp[i][room]) {
                    options += ways[i - 1][room - cost];
                }
            }
            ways[i][room] = options;
        }
    }
    cout << "Optimal selections: " << ways[n][capacity] << "\n";

    vector<vector<int>> suffix(n + 1, vector<int>(capacity + 1));
    for (int item = n - 1; item >= 0; item--) {
        for (int room = 0; room < capacity + 1; room++) {
            int skip = suffix[item + 1][room];
            suffix[item][room] = skip;
            if (room < weight[item]) {
                continue;
            }
            int freeSpace = room - weight[item];
            int include = suffix[item + 1][freeSpace] + value[item];
            if (include > skip) {
                suffix[item][room] = include;
            }
        }
    }

    int essential = 0;
    int optional = 0;
    for (int item = 0; item < n; item++) {
        int without = 0;
        int forced = -1;
        for (int budget = 0; budget < capacity + 1; budget++) {
            int rest = capacity - budget;
            int prefix = dp[item][budget];
            int excluded = prefix + suffix[item + 1][rest];
            if (excluded > without) {
                without = excluded;
            }
            if (rest < weight[item]) {
                continue;
            }
            int available = rest - weight[item];
            int included = prefix + value[item] + suffix[item + 1][available];
            if (included > forced) {
                forced = included;
            }
        }
        cout << "Item index: " << item << "\n";
        if (forced < optimum) {
            cout << "Never selected" << "\n";
            continue;
        }
        if (without < optimum) {
            essential += 1;
            int loss = optimum - without;
            cout << "Removal penalty: " << loss << "\n";
        } else {
            optional += 1;
            cout << "Interchangeable item" << "\n";
        }
    }
    cout << "Required items: " << essential << "\n";
    cout << "Optional items: " << optional << "\n";
    if (suffix[0][capacity] != optimum) {
        cout << "Inconsistent optimum" << "\n";
    } else {
        cout << "Forward and reverse tables agree" << "\n";
    }
    return 0;
}')
where id = 'd0000001-0000-4000-8000-000000000000';

update practice_contents
set code = replace(code,
    '    return 0;' || chr(10) || '}',
    '
    int vertices = 7;
    vector<vector<int>> distances(vertices, vector<int>(vertices));
    for (int src = 0; src < vertices; src++) {
        for (int dst = 0; dst < vertices; dst++) {
            if (src == dst) {
                distances[src][dst] = 0;
            } else {
                if (graph[src][dst] == 1) {
                    distances[src][dst] = 1;
                } else {
                    distances[src][dst] = vertices;
                }
            }
        }
    }
    for (int mid = 0; mid < vertices; mid++) {
        for (int src = 0; src < vertices; src++) {
            if (distances[src][mid] == vertices) {
                continue;
            }
            for (int dst = 0; dst < vertices; dst++) {
                int via = distances[src][mid] + distances[mid][dst];
                if (via < distances[src][dst]) {
                    distances[src][dst] = via;
                }
            }
        }
    }
    vector<int> eccentricity(vertices);

    int radius = vertices;
    int diameter = 0;
    for (int src = 0; src < vertices; src++) {
        int farthest = 0;
        int reachable = 0;
        for (int dst = 0; dst < vertices; dst++) {
            int hops = distances[src][dst];
            if (hops == vertices) {
                continue;
            }
            reachable += 1;
            if (hops > farthest) {
                farthest = hops;
            }
        }
        if (reachable < vertices) {
            cout << "Disconnected graph" << "\n";
            return 1;
        }
        eccentricity[src] = farthest;
        if (farthest < radius) {

            radius = farthest;
        }
        if (farthest > diameter) {
            diameter = farthest;
        }
    }
    cout << "Network radius: " << radius << "\n";
    cout << "Network diameter: " << diameter << "\n";
    for (int src = 0; src < vertices; src++) {
        if (eccentricity[src] == radius) {
            cout << "Central vertex: " << src << "\n";
        }
        for (int dst = src + 1; dst < vertices; dst++) {
            if (distances[src][dst] != diameter) {
                continue;
            }
            cout << "Diameter start: " << src << "\n";
            cout << "Diameter end: " << dst << "\n";
            int current = src;
            while (current != dst) {
                for (int neighbor = 0; neighbor < vertices; neighbor++) {
                    if (graph[current][neighbor] == 0) {
                        continue;
                    }
                    int hops = distances[neighbor][dst];
                    if (hops + 1 == distances[current][dst]) {
                        current = neighbor;
                        cout << "Next vertex: " << current << "\n";
                        break;
                    }
                }
            }
        }
    }
    return 0;
}')
where id = 'd0000002-0000-4000-8000-000000000000';

update practice_contents
set code = replace(code,
    '    }' || chr(10) || '}',
    '
        int length = values.length;
        int[] finish = new int[length];
        int[] minWidth = new int[length];
        Map<Integer, Integer> latest = new HashMap<>();
        latest.put(0, -1);
        int shortest = length + 1;
        int compactStart = -1;
        for (int end = 0; end < length; end++) {
            int balance = values[end];
            int required = balance - target;
            if (latest.containsKey(required)) {
                int begin = latest.get(required) + 1;
                int span = end - begin + 1;
                finish[end] = span;
                if (span < shortest) {
                    shortest = span;
                    compactStart = begin;
                }
            }
            latest.put(balance, end);
        }
        if (compactStart >= 0) {
            System.out.println("Shortest start: " + compactStart);
            System.out.println("Shortest width: " + shortest);
        }

        int combined = length + 1;
        int splitAt = -1;
        int running = length + 1;
        for (int end = 0; end < length; end++) {
            int span = finish[end];
            if (span > 0) {
                int before = end - span;
                if (before >= 0 && minWidth[before] <= length) {
                    int candidate = minWidth[before] + span;
                    if (candidate < combined) {

                        combined = candidate;
                        splitAt = before;
                    }
                }
                if (span < running) {
                    running = span;
                }
            }
            minWidth[end] = running;
        }
        if (splitAt >= 0) {
            System.out.println("Minimum pair length: " + combined);
            System.out.println("Split after: " + splitAt);
        } else {
            System.out.println("No disjoint pair");
        }
        int[] optimum = new int[length + 1];
        int[] previous = new int[length + 1];
        for (int end = 1; end < length + 1; end++) {
            optimum[end] = optimum[end - 1];
            previous[end] = end - 1;
            int span = finish[end - 1];
            if (span == 0) {
                continue;
            }
            int start = end - span;
            int take = optimum[start] + 1;
            if (take > optimum[end]) {
                optimum[end] = take;
                previous[end] = start;
            }
        }
        System.out.println("Maximum disjoint ranges: " + optimum[length]);

        int cursor = length;
        while (cursor > 0) {
            int prior = previous[cursor];
            if (optimum[cursor] != optimum[prior]) {
                System.out.println("Selected start: " + prior);
                int inclusive = cursor - 1;
                System.out.println("Selected end: " + inclusive);
            }
            cursor = prior;
        }
    }
}')
where id = 'd0000000-0000-4000-8000-000000000001';

update practice_contents
set code = replace(code,
    '    }' || chr(10) || '}',
    '        int[][] ways = new int[n + 1][capacity + 1];
        for (int room = 0; room < capacity + 1; room++) {
            ways[0][room] = 1;
        }
        for (int i = 1; i < n + 1; i++) {
            int cost = weight[i - 1];
            for (int room = 0; room < capacity + 1; room++) {
                int options = 0;
                if (dp[i][room] == dp[i - 1][room]) {
                    options += ways[i - 1][room];
                }
                if (room >= cost) {
                    int candidate = dp[i - 1][room - cost] + value[i - 1];
                    if (candidate == dp[i][room]) {
                        options += ways[i - 1][room - cost];
                    }
                }
                ways[i][room] = options;
            }
        }
        System.out.println("Optimal selections: " + ways[n][capacity]);
        int[][] suffix = new int[n + 1][capacity + 1];
        for (int item = n - 1; item >= 0; item--) {
            for (int room = 0; room < capacity + 1; room++) {
                int skip = suffix[item + 1][room];
                suffix[item][room] = skip;
                if (room < weight[item]) {
                    continue;
                }
                int freeSpace = room - weight[item];
                int include = suffix[item + 1][freeSpace] + value[item];
                if (include > skip) {
                    suffix[item][room] = include;
                }
            }
        }

        int essential = 0;
        int optional = 0;
        for (int item = 0; item < n; item++) {
            int without = 0;
            int forced = -1;
            for (int budget = 0; budget < capacity + 1; budget++) {
                int rest = capacity - budget;
                int prefix = dp[item][budget];
                int excluded = prefix + suffix[item + 1][rest];
                if (excluded > without) {
                    without = excluded;
                }
                if (rest < weight[item]) {
                    continue;
                }
                int available = rest - weight[item];
                int included = prefix + value[item] + suffix[item + 1][available];
                if (included > forced) {
                    forced = included;
                }
            }
            System.out.println("Item index: " + item);
            if (forced < optimum) {
                System.out.println("Never selected");
                continue;
            }
            if (without < optimum) {
                essential += 1;
                int loss = optimum - without;
                System.out.println("Removal penalty: " + loss);
            } else {
                optional += 1;
                System.out.println("Interchangeable item");
            }
        }
        System.out.println("Required items: " + essential);
        System.out.println("Optional items: " + optional);
        if (suffix[0][capacity] != optimum) {
            System.out.println("Inconsistent optimum");
        } else {
            System.out.println("Forward and reverse tables agree");
        }
    }
}')
where id = 'd0000001-0000-4000-8000-000000000001';

update practice_contents
set code = replace(code,
    '    }' || chr(10) || '}',
    '
        int vertices = 7;
        int[][] distances = new int[vertices][vertices];
        for (int src = 0; src < vertices; src++) {
            for (int dst = 0; dst < vertices; dst++) {
                if (src == dst) {
                    distances[src][dst] = 0;
                } else {
                    if (graph[src][dst] == 1) {
                        distances[src][dst] = 1;
                    } else {
                        distances[src][dst] = vertices;
                    }
                }
            }
        }
        for (int mid = 0; mid < vertices; mid++) {
            for (int src = 0; src < vertices; src++) {
                if (distances[src][mid] == vertices) {
                    continue;
                }
                for (int dst = 0; dst < vertices; dst++) {
                    int via = distances[src][mid] + distances[mid][dst];
                    if (via < distances[src][dst]) {
                        distances[src][dst] = via;
                    }
                }
            }
        }
        int[] eccentricity = new int[vertices];

        int radius = vertices;
        int diameter = 0;
        for (int src = 0; src < vertices; src++) {
            int farthest = 0;
            int reachable = 0;
            for (int dst = 0; dst < vertices; dst++) {
                int hops = distances[src][dst];
                if (hops == vertices) {
                    continue;
                }
                reachable += 1;
                if (hops > farthest) {
                    farthest = hops;
                }
            }
            if (reachable < vertices) {
                System.out.println("Disconnected graph");
                return;
            }
            eccentricity[src] = farthest;
            if (farthest < radius) {

                radius = farthest;
            }
            if (farthest > diameter) {
                diameter = farthest;
            }
        }
        System.out.println("Network radius: " + radius);
        System.out.println("Network diameter: " + diameter);
        for (int src = 0; src < vertices; src++) {
            if (eccentricity[src] == radius) {
                System.out.println("Central vertex: " + src);
            }
            for (int dst = src + 1; dst < vertices; dst++) {
                if (distances[src][dst] != diameter) {
                    continue;
                }
                System.out.println("Diameter start: " + src);
                System.out.println("Diameter end: " + dst);
                int current = src;
                while (current != dst) {
                    for (int neighbor = 0; neighbor < vertices; neighbor++) {
                        if (graph[current][neighbor] == 0) {
                            continue;
                        }
                        int hops = distances[neighbor][dst];
                        if (hops + 1 == distances[current][dst]) {
                            current = neighbor;
                            System.out.println("Next vertex: " + current);
                            break;
                        }
                    }
                }
            }
        }
    }
}')
where id = 'd0000002-0000-4000-8000-000000000001';

update practice_contents
set code = replace(code,
    '' || chr(10) || 'if __name__ == "__main__":' || chr(10) || '    main()',
    '    length = len(values)
    finish = [0] * (length)
    minWidth = [0] * (length)
    latest = {}
    latest[0] = -1
    shortest = length + 1
    compactStart = -1
    for end in range(0, length):
        balance = values[end]
        required = balance - target
        if required in latest:
            begin = latest[required] + 1
            span = end - begin + 1
            finish[end] = span
            if span < shortest:
                shortest = span
                compactStart = begin
        latest[balance] = end
    if compactStart >= 0:
        print("Shortest start:", compactStart)
        print("Shortest width:", shortest)

    combined = length + 1
    splitAt = -1
    running = length + 1
    for end in range(0, length):
        span = finish[end]
        if span > 0:
            before = end - span
            if before >= 0 and minWidth[before] <= length:
                candidate = minWidth[before] + span
                if candidate < combined:

                    combined = candidate
                    splitAt = before
            if span < running:
                running = span
        minWidth[end] = running
    if splitAt >= 0:
        print("Minimum pair length:", combined)
        print("Split after:", splitAt)
    else:
        print("No disjoint pair")

    optimum = [0] * (length + 1)
    previous = [0] * (length + 1)
    for end in range(1, length + 1):
        optimum[end] = optimum[end - 1]
        previous[end] = end - 1
        span = finish[end - 1]
        if span == 0:
            continue
        start = end - span
        take = optimum[start] + 1
        if take > optimum[end]:
            optimum[end] = take
            previous[end] = start
    print("Maximum disjoint ranges:", optimum[length])

    cursor = length
    while cursor > 0:
        prior = previous[cursor]
        if optimum[cursor] != optimum[prior]:
            print("Selected start:", prior)
            inclusive = cursor - 1
            print("Selected end:", inclusive)
        cursor = prior


if __name__ == "__main__":
    main()')
where id = 'd0000000-0000-4000-8000-000000000002';

update practice_contents
set code = replace(code,
    '' || chr(10) || 'if __name__ == "__main__":' || chr(10) || '    main()',
    '    ways = [[0] * (capacity + 1) for _ in range(n + 1)]
    for room in range(0, capacity + 1):
        ways[0][room] = 1
    for i in range(1, n + 1):
        cost = weight[i - 1]
        for room in range(0, capacity + 1):
            options = 0
            if dp[i][room] == dp[i - 1][room]:
                options += ways[i - 1][room]
            if room >= cost:
                candidate = dp[i - 1][room - cost] + value[i - 1]
                if candidate == dp[i][room]:
                    options += ways[i - 1][room - cost]
            ways[i][room] = options

    print("Optimal selections:", ways[n][capacity])

    suffix = [[0] * (capacity + 1) for _ in range(n + 1)]

    for item in range(n - 1, 0 - 1, -1):
        for room in range(0, capacity + 1):
            skip = suffix[item + 1][room]
            suffix[item][room] = skip
            if room < weight[item]:
                continue
            freeSpace = room - weight[item]
            include = suffix[item + 1][freeSpace] + value[item]
            if include > skip:
                suffix[item][room] = include

    essential = 0
    optional = 0
    for item in range(0, n):
        without = 0
        forced = -1
        for budget in range(0, capacity + 1):
            rest = capacity - budget
            prefix = dp[item][budget]
            excluded = prefix + suffix[item + 1][rest]
            if excluded > without:
                without = excluded
            if rest < weight[item]:
                continue
            available = rest - weight[item]
            included = prefix + value[item] + suffix[item + 1][available]
            if included > forced:
                forced = included
        print("Item index:", item)
        if forced < optimum:
            print("Never selected")
            continue
        if without < optimum:
            essential += 1
            loss = optimum - without
            print("Removal penalty:", loss)
        else:
            optional += 1
            print("Interchangeable item")
    print("Required items:", essential)
    print("Optional items:", optional)
    if suffix[0][capacity] != optimum:
        print("Inconsistent optimum")
    else:
        print("Forward and reverse tables agree")


if __name__ == "__main__":
    main()')
where id = 'd0000001-0000-4000-8000-000000000002';

update practice_contents
set code = replace(code,
    '' || chr(10) || 'if __name__ == "__main__":' || chr(10) || '    main()',
    '    vertices = 7
    distances = [[0] * (vertices) for _ in range(vertices)]
    for src in range(0, vertices):
        for dst in range(0, vertices):
            if src == dst:
                distances[src][dst] = 0
            else:
                if graph[src][dst] == 1:
                    distances[src][dst] = 1
                else:
                    distances[src][dst] = vertices
    for mid in range(0, vertices):
        for src in range(0, vertices):
            if distances[src][mid] == vertices:
                continue
            for dst in range(0, vertices):
                via = distances[src][mid] + distances[mid][dst]
                if via < distances[src][dst]:
                    distances[src][dst] = via
    eccentricity = [0] * (vertices)

    radius = vertices
    diameter = 0
    for src in range(0, vertices):
        farthest = 0
        reachable = 0
        for dst in range(0, vertices):
            hops = distances[src][dst]
            if hops == vertices:
                continue
            reachable += 1
            if hops > farthest:
                farthest = hops
        if reachable < vertices:
            print("Disconnected graph")
            return
        eccentricity[src] = farthest
        if farthest < radius:

            radius = farthest
        if farthest > diameter:
            diameter = farthest

    print("Network radius:", radius)
    print("Network diameter:", diameter)
    for src in range(0, vertices):
        if eccentricity[src] == radius:
            print("Central vertex:", src)
        for dst in range(src + 1, vertices):
            if distances[src][dst] != diameter:
                continue
            print("Diameter start:", src)
            print("Diameter end:", dst)
            current = src
            while current != dst:
                for neighbor in range(0, vertices):
                    if graph[current][neighbor] == 0:
                        continue
                    hops = distances[neighbor][dst]
                    if hops + 1 == distances[current][dst]:
                        current = neighbor
                        print("Next vertex:", current)
                        break


if __name__ == "__main__":
    main()')
where id = 'd0000002-0000-4000-8000-000000000002';

update practice_contents
set code = 'def minCuts(data):
    n = len(data)
    if n < 2:
        return 0

    palindrome = [
        [0] * n
        for _ in range(n)
    ]
    for end in range(0, n):
        for start in range(end, 0 - 1, -1):
            if data[start] != data[end]:
                continue
            if end - start <= 1:
                palindrome[start][end] = 1
            else:
                palindrome[start][end] = palindrome[start + 1][end - 1]

    parts = [0] * (n + 1)
    previous = [0] * (n + 1)
    for end in range(1, n + 1):
        parts[end] = end
        previous[end] = end - 1
        for start in range(0, end):
            if palindrome[start][end - 1] == 0:
                continue
            candidate = parts[start] + 1
            if candidate < parts[end]:
                parts[end] = candidate
                previous[end] = start
            if parts[end] == 1:
                break

    cursor = n
    cuts = 0
    while cursor > 0:
        left = previous[cursor]
        right = cursor - 1
        while left < right:
            if data[left] != data[right]:
                return -1
            left += 1
            right -= 1
        cursor = previous[cursor]
        if cursor > 0:
            cuts += 1

    if cuts + 1 != parts[n]:
        raise ValueError("Invalid partition trace")
    return cuts'
where id = 'd0000003-0000-4000-8000-000000000002';

update practice_contents
set code = 'def shortestCover(data):
    needed = {}

    for i in range(0, len(data)):
        key = data[i]
        if key not in needed:
            needed[key] = 0
        total = needed[key]
        needed[key] = total + 1

    n = len(data)
    if n == 0:
        return 0

    missing = len(needed)
    left = 0
    best = n
    seen = {}

    for right in range(0, n):
        add = data[right]
        if add not in seen:
            seen[add] = 0
        count = seen[add]
        if count == 0:
            missing -= 1
        seen[add] = count + 1
        if missing > 0:
            continue

        while left <= right:
            drop = data[left]
            frequency = seen[drop]
            if frequency == 1:
                break
            seen[drop] = frequency - 1
            left += 1

        width = right - left + 1
        if width < best:
            best = width

        first = data[left]
        if needed[first] == 1:
            break
        seen[first] = 0
        missing += 1
        left += 1

    return best'
where id = 'd0000004-0000-4000-8000-000000000002';

update practice_contents
set code = 'def largestGroup(data):
    n = len(data)
    parent = [0] * (n)
    for i in range(0, n):
        parent[i] = i

    sizes = [0] * (n)
    for i in range(0, n):
        sizes[i] = 1

    best = 0
    for i in range(0, n):
        a = i
        b = data[i]
        if b < 0 or b >= n:
            return -1
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        while parent[b] != b:
            parent[b] = parent[parent[b]]
            b = parent[b]

        if a != b:
            if sizes[a] < sizes[b]:
                temp = a
                a = b
                b = temp
            parent[b] = a
            sizes[a] += sizes[b]
            sizes[b] = 0
        if sizes[a] > best:
            best = sizes[a]

    total = 0
    for i in range(0, n):
        root = i
        while parent[root] != root:
            root = parent[root]
        parent[i] = root
        if root == i:
            total += sizes[root]
        else:
            if sizes[i] != 0:
                return -1

    if total != n:
        return -1

    return best'
where id = 'd0000005-0000-4000-8000-000000000002';

update practice_contents
set code = replace(code,
    '}' || chr(10) || '' || chr(10) || 'main();',
    '
    let length = values.length;
    const finish = Array(length).fill(0);
    const minWidth = Array(length).fill(0);
    const latest = new Map();
    latest.set(0, -1);
    let shortest = length + 1;
    let compactStart = -1;
    for (let end = 0; end < length; end++) {
        let balance = values[end];
        let required = balance - target;
        if (latest.has(required)) {
            let begin = latest.get(required) + 1;
            let span = end - begin + 1;
            finish[end] = span;
            if (span < shortest) {
                shortest = span;
                compactStart = begin;
            }
        }
        latest.set(balance, end);
    }
    if (compactStart >= 0) {
        console.log("Shortest start: " + compactStart);
        console.log("Shortest width: " + shortest);
    }

    let combined = length + 1;
    let splitAt = -1;
    let running = length + 1;
    for (let end = 0; end < length; end++) {
        let span = finish[end];
        if (span > 0) {
            let before = end - span;
            if (before >= 0 && minWidth[before] <= length) {
                let candidate = minWidth[before] + span;
                if (candidate < combined) {

                    combined = candidate;
                    splitAt = before;
                }
            }
            if (span < running) {
                running = span;
            }
        }
        minWidth[end] = running;
    }
    if (splitAt >= 0) {
        console.log("Minimum pair length: " + combined);
        console.log("Split after: " + splitAt);
    } else {
        console.log("No disjoint pair");
    }
    const optimum = Array(length + 1).fill(0);
    const previous = Array(length + 1).fill(0);
    for (let end = 1; end < length + 1; end++) {
        optimum[end] = optimum[end - 1];
        previous[end] = end - 1;
        let span = finish[end - 1];
        if (span == 0) {
            continue;
        }
        let start = end - span;
        let take = optimum[start] + 1;
        if (take > optimum[end]) {
            optimum[end] = take;
            previous[end] = start;
        }
    }
    console.log("Maximum disjoint ranges: " + optimum[length]);

    let cursor = length;
    while (cursor > 0) {
        let prior = previous[cursor];
        if (optimum[cursor] != optimum[prior]) {
            console.log("Selected start: " + prior);
            let inclusive = cursor - 1;
            console.log("Selected end: " + inclusive);
        }
        cursor = prior;
    }
}

main();')
where id = 'd0000000-0000-4000-8000-000000000003';

update practice_contents
set code = replace(code,
    '}' || chr(10) || '' || chr(10) || 'main();',
    '
    const ways = Array.from({ length: n + 1 }, () => Array(capacity + 1).fill(0));
    for (let room = 0; room < capacity + 1; room++) {
        ways[0][room] = 1;
    }
    for (let i = 1; i < n + 1; i++) {
        let cost = weight[i - 1];
        for (let room = 0; room < capacity + 1; room++) {
            let options = 0;
            if (dp[i][room] == dp[i - 1][room]) {
                options += ways[i - 1][room];
            }
            if (room >= cost) {
                let candidate = dp[i - 1][room - cost] + value[i - 1];
                if (candidate == dp[i][room]) {
                    options += ways[i - 1][room - cost];
                }
            }
            ways[i][room] = options;
        }
    }
    console.log("Optimal selections: " + ways[n][capacity]);

    const suffix = Array.from({ length: n + 1 }, () => Array(capacity + 1).fill(0));
    for (let item = n - 1; item >= 0; item--) {
        for (let room = 0; room < capacity + 1; room++) {
            let skip = suffix[item + 1][room];
            suffix[item][room] = skip;
            if (room < weight[item]) {
                continue;
            }
            let freeSpace = room - weight[item];
            let include = suffix[item + 1][freeSpace] + value[item];
            if (include > skip) {
                suffix[item][room] = include;
            }
        }
    }

    let essential = 0;
    let optional = 0;
    for (let item = 0; item < n; item++) {
        let without = 0;
        let forced = -1;
        for (let budget = 0; budget < capacity + 1; budget++) {
            let rest = capacity - budget;
            let prefix = dp[item][budget];
            let excluded = prefix + suffix[item + 1][rest];
            if (excluded > without) {
                without = excluded;
            }
            if (rest < weight[item]) {
                continue;
            }
            let available = rest - weight[item];
            let included = prefix + value[item] + suffix[item + 1][available];
            if (included > forced) {
                forced = included;
            }
        }
        console.log("Item index: " + item);
        if (forced < optimum) {
            console.log("Never selected");
            continue;
        }
        if (without < optimum) {
            essential += 1;
            let loss = optimum - without;
            console.log("Removal penalty: " + loss);
        } else {
            optional += 1;
            console.log("Interchangeable item");
        }
    }
    console.log("Required items: " + essential);
    console.log("Optional items: " + optional);
    if (suffix[0][capacity] != optimum) {
        console.log("Inconsistent optimum");
    } else {
        console.log("Forward and reverse tables agree");
    }
}

main();')
where id = 'd0000001-0000-4000-8000-000000000003';

update practice_contents
set code = replace(code,
    '}' || chr(10) || '' || chr(10) || 'main();',
    '
    let vertices = 7;
    const distances = Array.from({ length: vertices }, () => Array(vertices).fill(0));
    for (let src = 0; src < vertices; src++) {
        for (let dst = 0; dst < vertices; dst++) {
            if (src == dst) {
                distances[src][dst] = 0;
            } else {
                if (graph[src][dst] == 1) {
                    distances[src][dst] = 1;
                } else {
                    distances[src][dst] = vertices;
                }
            }
        }
    }
    for (let mid = 0; mid < vertices; mid++) {
        for (let src = 0; src < vertices; src++) {
            if (distances[src][mid] == vertices) {
                continue;
            }
            for (let dst = 0; dst < vertices; dst++) {
                let via = distances[src][mid] + distances[mid][dst];
                if (via < distances[src][dst]) {
                    distances[src][dst] = via;
                }
            }
        }
    }
    const eccentricity = Array(vertices).fill(0);

    let radius = vertices;
    let diameter = 0;
    for (let src = 0; src < vertices; src++) {
        let farthest = 0;
        let reachable = 0;
        for (let dst = 0; dst < vertices; dst++) {
            let hops = distances[src][dst];
            if (hops == vertices) {
                continue;
            }
            reachable += 1;
            if (hops > farthest) {
                farthest = hops;
            }
        }
        if (reachable < vertices) {
            console.log("Disconnected graph");
            return;
        }
        eccentricity[src] = farthest;
        if (farthest < radius) {

            radius = farthest;
        }
        if (farthest > diameter) {
            diameter = farthest;
        }
    }
    console.log("Network radius: " + radius);
    console.log("Network diameter: " + diameter);
    for (let src = 0; src < vertices; src++) {
        if (eccentricity[src] == radius) {
            console.log("Central vertex: " + src);
        }
        for (let dst = src + 1; dst < vertices; dst++) {
            if (distances[src][dst] != diameter) {
                continue;
            }
            console.log("Diameter start: " + src);
            console.log("Diameter end: " + dst);
            let current = src;
            while (current != dst) {
                for (let neighbor = 0; neighbor < vertices; neighbor++) {
                    if (graph[current][neighbor] == 0) {
                        continue;
                    }
                    let hops = distances[neighbor][dst];
                    if (hops + 1 == distances[current][dst]) {
                        current = neighbor;
                        console.log("Next vertex: " + current);
                        break;
                    }
                }
            }
        }
    }
}

main();')
where id = 'd0000002-0000-4000-8000-000000000003';

update practice_contents
set code = replace(code,
    '}' || chr(10) || '' || chr(10) || 'main();',
    '
    let length = values.length;
    const finish = Array<number>(length).fill(0);
    const minWidth = Array<number>(length).fill(0);
    const latest = new Map<number, number>();
    latest.set(0, -1);
    let shortest = length + 1;
    let compactStart = -1;
    for (let end = 0; end < length; end++) {
        let balance = values[end];
        let required = balance - target;
        if (latest.has(required)) {
            let begin = latest.get(required)! + 1;
            let span = end - begin + 1;
            finish[end] = span;
            if (span < shortest) {
                shortest = span;
                compactStart = begin;
            }
        }
        latest.set(balance, end);
    }
    if (compactStart >= 0) {
        console.log("Shortest start: " + compactStart);
        console.log("Shortest width: " + shortest);
    }

    let combined = length + 1;
    let splitAt = -1;
    let running = length + 1;
    for (let end = 0; end < length; end++) {
        let span = finish[end];
        if (span > 0) {
            let before = end - span;
            if (before >= 0 && minWidth[before] <= length) {
                let candidate = minWidth[before] + span;
                if (candidate < combined) {

                    combined = candidate;
                    splitAt = before;
                }
            }
            if (span < running) {
                running = span;
            }
        }
        minWidth[end] = running;
    }
    if (splitAt >= 0) {
        console.log("Minimum pair length: " + combined);
        console.log("Split after: " + splitAt);
    } else {
        console.log("No disjoint pair");
    }
    const optimum = Array<number>(length + 1).fill(0);
    const previous = Array<number>(length + 1).fill(0);
    for (let end = 1; end < length + 1; end++) {
        optimum[end] = optimum[end - 1];
        previous[end] = end - 1;
        let span = finish[end - 1];
        if (span == 0) {
            continue;
        }
        let start = end - span;
        let take = optimum[start] + 1;
        if (take > optimum[end]) {
            optimum[end] = take;
            previous[end] = start;
        }
    }
    console.log("Maximum disjoint ranges: " + optimum[length]);

    let cursor = length;
    while (cursor > 0) {
        let prior = previous[cursor];
        if (optimum[cursor] != optimum[prior]) {
            console.log("Selected start: " + prior);
            let inclusive = cursor - 1;
            console.log("Selected end: " + inclusive);
        }
        cursor = prior;
    }
}

main();')
where id = 'd0000000-0000-4000-8000-000000000004';

update practice_contents
set code = replace(code,
    '}' || chr(10) || '' || chr(10) || 'main();',
    '
    const ways = Array.from({ length: n + 1 }, () => Array<number>(capacity + 1).fill(0));
    for (let room = 0; room < capacity + 1; room++) {
        ways[0][room] = 1;
    }
    for (let i = 1; i < n + 1; i++) {
        let cost = weight[i - 1];
        for (let room = 0; room < capacity + 1; room++) {
            let options = 0;
            if (dp[i][room] == dp[i - 1][room]) {
                options += ways[i - 1][room];
            }
            if (room >= cost) {
                let candidate = dp[i - 1][room - cost] + value[i - 1];
                if (candidate == dp[i][room]) {
                    options += ways[i - 1][room - cost];
                }
            }
            ways[i][room] = options;
        }
    }
    console.log("Optimal selections: " + ways[n][capacity]);

    const suffix = Array.from({ length: n + 1 }, () => Array<number>(capacity + 1).fill(0));
    for (let item = n - 1; item >= 0; item--) {
        for (let room = 0; room < capacity + 1; room++) {
            let skip = suffix[item + 1][room];
            suffix[item][room] = skip;
            if (room < weight[item]) {
                continue;
            }
            let freeSpace = room - weight[item];
            let include = suffix[item + 1][freeSpace] + value[item];
            if (include > skip) {
                suffix[item][room] = include;
            }
        }
    }

    let essential = 0;
    let optional = 0;
    for (let item = 0; item < n; item++) {
        let without = 0;
        let forced = -1;
        for (let budget = 0; budget < capacity + 1; budget++) {
            let rest = capacity - budget;
            let prefix = dp[item][budget];
            let excluded = prefix + suffix[item + 1][rest];
            if (excluded > without) {
                without = excluded;
            }
            if (rest < weight[item]) {
                continue;
            }
            let available = rest - weight[item];
            let included = prefix + value[item] + suffix[item + 1][available];
            if (included > forced) {
                forced = included;
            }
        }
        console.log("Item index: " + item);
        if (forced < optimum) {
            console.log("Never selected");
            continue;
        }
        if (without < optimum) {
            essential += 1;
            let loss = optimum - without;
            console.log("Removal penalty: " + loss);
        } else {
            optional += 1;
            console.log("Interchangeable item");
        }
    }
    console.log("Required items: " + essential);
    console.log("Optional items: " + optional);
    if (suffix[0][capacity] != optimum) {
        console.log("Inconsistent optimum");
    } else {
        console.log("Forward and reverse tables agree");
    }
}

main();')
where id = 'd0000001-0000-4000-8000-000000000004';

update practice_contents
set code = replace(code,
    '}' || chr(10) || '' || chr(10) || 'main();',
    '
    let vertices = 7;
    const distances = Array.from({ length: vertices }, () => Array<number>(vertices).fill(0));
    for (let src = 0; src < vertices; src++) {
        for (let dst = 0; dst < vertices; dst++) {
            if (src == dst) {
                distances[src][dst] = 0;
            } else {
                if (graph[src][dst] == 1) {
                    distances[src][dst] = 1;
                } else {
                    distances[src][dst] = vertices;
                }
            }
        }
    }
    for (let mid = 0; mid < vertices; mid++) {
        for (let src = 0; src < vertices; src++) {
            if (distances[src][mid] == vertices) {
                continue;
            }
            for (let dst = 0; dst < vertices; dst++) {
                let via = distances[src][mid] + distances[mid][dst];
                if (via < distances[src][dst]) {
                    distances[src][dst] = via;
                }
            }
        }
    }
    const eccentricity = Array<number>(vertices).fill(0);

    let radius = vertices;
    let diameter = 0;
    for (let src = 0; src < vertices; src++) {
        let farthest = 0;
        let reachable = 0;
        for (let dst = 0; dst < vertices; dst++) {
            let hops = distances[src][dst];
            if (hops == vertices) {
                continue;
            }
            reachable += 1;
            if (hops > farthest) {
                farthest = hops;
            }
        }
        if (reachable < vertices) {
            console.log("Disconnected graph");
            return;
        }
        eccentricity[src] = farthest;
        if (farthest < radius) {

            radius = farthest;
        }
        if (farthest > diameter) {
            diameter = farthest;
        }
    }
    console.log("Network radius: " + radius);
    console.log("Network diameter: " + diameter);
    for (let src = 0; src < vertices; src++) {
        if (eccentricity[src] == radius) {
            console.log("Central vertex: " + src);
        }
        for (let dst = src + 1; dst < vertices; dst++) {
            if (distances[src][dst] != diameter) {
                continue;
            }
            console.log("Diameter start: " + src);
            console.log("Diameter end: " + dst);
            let current = src;
            while (current != dst) {
                for (let neighbor = 0; neighbor < vertices; neighbor++) {
                    if (graph[current][neighbor] == 0) {
                        continue;
                    }
                    let hops = distances[neighbor][dst];
                    if (hops + 1 == distances[current][dst]) {
                        current = neighbor;
                        console.log("Next vertex: " + current);
                        break;
                    }
                }
            }
        }
    }
}

main();')
where id = 'd0000002-0000-4000-8000-000000000004';

update practice_contents
set code = replace(code,
    '    return 0;' || chr(10) || '}',
    '
    int length = (int)(sizeof(values) / sizeof(values[0]));
    int finish[length];
    memset(finish, 0, sizeof(finish));
    int minWidth[length];
    memset(minWidth, 0, sizeof(minWidth));
    int latest[256] = {0};
    latest[32] = 1;
    int shortest = length + 1;
    int compactStart = -1;
    for (int end = 0; end < length; end++) {
        int balance = values[end];
        int required = balance - target;
        if (latest[required + 32] != 0) {
            int begin = latest[required + 32] - 1;
            int span = end - begin + 1;
            finish[end] = span;
            if (span < shortest) {
                shortest = span;
                compactStart = begin;
            }
        }
        latest[balance + 32] = end + 2;
    }
    if (compactStart >= 0) {
        printf("Shortest start: %d\n", compactStart);
        printf("Shortest width: %d\n", shortest);
    }

    int combined = length + 1;
    int splitAt = -1;
    int running = length + 1;
    for (int end = 0; end < length; end++) {
        int span = finish[end];
        if (span > 0) {
            int before = end - span;
            if (before >= 0 && minWidth[before] <= length) {
                int candidate = minWidth[before] + span;
                if (candidate < combined) {

                    combined = candidate;
                    splitAt = before;
                }
            }
            if (span < running) {
                running = span;
            }
        }
        minWidth[end] = running;
    }
    if (splitAt >= 0) {
        printf("Minimum pair length: %d\n", combined);
        printf("Split after: %d\n", splitAt);
    } else {
        printf("No disjoint pair\n");
    }
    int optimum[length + 1];
    memset(optimum, 0, sizeof(optimum));
    int previous[length + 1];
    memset(previous, 0, sizeof(previous));
    for (int end = 1; end < length + 1; end++) {
        optimum[end] = optimum[end - 1];
        previous[end] = end - 1;
        int span = finish[end - 1];
        if (span == 0) {
            continue;
        }
        int start = end - span;
        int take = optimum[start] + 1;
        if (take > optimum[end]) {
            optimum[end] = take;
            previous[end] = start;
        }
    }
    printf("Maximum disjoint ranges: %d\n", optimum[length]);

    int cursor = length;
    while (cursor > 0) {
        int prior = previous[cursor];
        if (optimum[cursor] != optimum[prior]) {
            printf("Selected start: %d\n", prior);
            int inclusive = cursor - 1;
            printf("Selected end: %d\n", inclusive);
        }
        cursor = prior;
    }
    return 0;
}')
where id = 'd0000000-0000-4000-8000-000000000005';

update practice_contents
set code = replace(code,
    '    return 0;' || chr(10) || '}',
    '
    int ways[n + 1][capacity + 1];
    memset(ways, 0, sizeof(ways));
    for (int room = 0; room < capacity + 1; room++) {
        ways[0][room] = 1;
    }
    for (int i = 1; i < n + 1; i++) {
        int cost = weight[i - 1];
        for (int room = 0; room < capacity + 1; room++) {
            int options = 0;
            if (dp[i][room] == dp[i - 1][room]) {
                options += ways[i - 1][room];
            }
            if (room >= cost) {
                int candidate = dp[i - 1][room - cost] + value[i - 1];
                if (candidate == dp[i][room]) {
                    options += ways[i - 1][room - cost];
                }
            }
            ways[i][room] = options;
        }
    }
    printf("Optimal selections: %d\n", ways[n][capacity]);

    int suffix[n + 1][capacity + 1];
    memset(suffix, 0, sizeof(suffix));
    for (int item = n - 1; item >= 0; item--) {
        for (int room = 0; room < capacity + 1; room++) {
            int skip = suffix[item + 1][room];
            suffix[item][room] = skip;
            if (room < weight[item]) {
                continue;
            }
            int freeSpace = room - weight[item];
            int include = suffix[item + 1][freeSpace] + value[item];
            if (include > skip) {
                suffix[item][room] = include;
            }
        }
    }

    int essential = 0;
    int optional = 0;
    for (int item = 0; item < n; item++) {
        int without = 0;
        int forced = -1;
        for (int budget = 0; budget < capacity + 1; budget++) {
            int rest = capacity - budget;
            int prefix = dp[item][budget];
            int excluded = prefix + suffix[item + 1][rest];
            if (excluded > without) {
                without = excluded;
            }
            if (rest < weight[item]) {
                continue;
            }
            int available = rest - weight[item];
            int included = prefix + value[item] + suffix[item + 1][available];
            if (included > forced) {
                forced = included;
            }
        }
        printf("Item index: %d\n", item);
        if (forced < optimum) {
            printf("Never selected\n");
            continue;
        }
        if (without < optimum) {
            essential += 1;
            int loss = optimum - without;
            printf("Removal penalty: %d\n", loss);
        } else {
            optional += 1;
            printf("Interchangeable item\n");
        }
    }
    printf("Required items: %d\n", essential);
    printf("Optional items: %d\n", optional);
    if (suffix[0][capacity] != optimum) {
        printf("Inconsistent optimum\n");
    } else {
        printf("Forward and reverse tables agree\n");
    }
    return 0;
}')
where id = 'd0000001-0000-4000-8000-000000000005';

update practice_contents
set code = replace(code,
    '    return 0;' || chr(10) || '}',
    '
    int vertices = 7;
    int distances[vertices][vertices];
    memset(distances, 0, sizeof(distances));
    for (int src = 0; src < vertices; src++) {
        for (int dst = 0; dst < vertices; dst++) {
            if (src == dst) {
                distances[src][dst] = 0;
            } else {
                if (graph[src][dst] == 1) {
                    distances[src][dst] = 1;
                } else {
                    distances[src][dst] = vertices;
                }
            }
        }
    }
    for (int mid = 0; mid < vertices; mid++) {
        for (int src = 0; src < vertices; src++) {
            if (distances[src][mid] == vertices) {
                continue;
            }
            for (int dst = 0; dst < vertices; dst++) {
                int via = distances[src][mid] + distances[mid][dst];
                if (via < distances[src][dst]) {
                    distances[src][dst] = via;
                }
            }
        }
    }
    int eccentricity[vertices];
    memset(eccentricity, 0, sizeof(eccentricity));

    int radius = vertices;
    int diameter = 0;
    for (int src = 0; src < vertices; src++) {
        int farthest = 0;
        int reachable = 0;
        for (int dst = 0; dst < vertices; dst++) {
            int hops = distances[src][dst];
            if (hops == vertices) {
                continue;
            }
            reachable += 1;
            if (hops > farthest) {
                farthest = hops;
            }
        }
        if (reachable < vertices) {
            printf("Disconnected graph\n");
            return 1;
        }
        eccentricity[src] = farthest;
        if (farthest < radius) {

            radius = farthest;
        }
        if (farthest > diameter) {
            diameter = farthest;
        }
    }
    printf("Network radius: %d\n", radius);
    printf("Network diameter: %d\n", diameter);
    for (int src = 0; src < vertices; src++) {
        if (eccentricity[src] == radius) {
            printf("Central vertex: %d\n", src);
        }
        for (int dst = src + 1; dst < vertices; dst++) {
            if (distances[src][dst] != diameter) {
                continue;
            }
            printf("Diameter start: %d\n", src);
            printf("Diameter end: %d\n", dst);
            int current = src;
            while (current != dst) {
                for (int neighbor = 0; neighbor < vertices; neighbor++) {
                    if (graph[current][neighbor] == 0) {
                        continue;
                    }
                    int hops = distances[neighbor][dst];
                    if (hops + 1 == distances[current][dst]) {
                        current = neighbor;
                        printf("Next vertex: %d\n", current);
                        break;
                    }
                }
            }
        }
    }
    return 0;
}')
where id = 'd0000002-0000-4000-8000-000000000005';

update practice_contents
set code = replace(code,
    ')' || chr(10) || '' || chr(10) || 'SELECT' || chr(10) || '    node AS destination,' || chr(10) || '    path AS cheapest_route,' || chr(10) || '    distance,' || chr(10) || '    hops,' || chr(10) || '    alternatives - 1 AS other_paths' || chr(10) || 'FROM ranked' || chr(10) || 'WHERE choice = 1' || chr(10) || '  AND node <> 1' || chr(10) || 'ORDER BY distance, destination;',
    '),
preferred AS (
    SELECT
        node,
        path,
        distance,
        hops,
        alternatives
    FROM ranked
    WHERE choice = 1
      AND node <> 1
),
backup_routes AS (
    SELECT
        node,
        path,
        distance,
        hops
    FROM ranked
    WHERE choice = 2
),
edge_usage AS (
    SELECT
        e.src,
        e.dst,
        COUNT(*) AS uses
    FROM preferred p
    JOIN edges e
        ON p.path LIKE ''%/'' || e.src || ''/'' || e.dst || ''/%''
    GROUP BY e.src, e.dst
),
impact AS (
    SELECT
        p.node,
        e.src,
        e.dst,
        e.uses,
        ROW_NUMBER() OVER (
            PARTITION BY p.node
            ORDER BY e.uses DESC, e.src, e.dst
        ) AS importance
    FROM preferred p
    JOIN edge_usage e
        ON p.path LIKE ''%/'' || e.src || ''/'' || e.dst || ''/%''
),
failover AS (
    SELECT
        r.node,
        r.path,
        r.distance,
        ROW_NUMBER() OVER (
            PARTITION BY r.node
            ORDER BY r.distance, r.hops, r.path
        ) AS priority
    FROM routes r
    JOIN impact i
        ON r.node = i.node
       AND i.importance = 1
    WHERE r.path NOT LIKE ''%/'' || i.src || ''/'' || i.dst || ''/%''
),
report AS (
    SELECT
        p.node,
        p.path,
        p.distance,
        p.hops,
        p.alternatives - 1 AS other_paths,
        b.path AS second_path,
        b.distance - p.distance AS second_cost_delta,
        i.src AS critical_from,
        i.dst AS critical_to,
        i.uses AS affected_destinations,
        f.path AS detour,
        f.distance - p.distance AS extra_cost
    FROM preferred p
    JOIN impact i
        ON i.node = p.node
       AND i.importance = 1
    LEFT JOIN backup_routes b
        ON b.node = p.node
    LEFT JOIN failover f
        ON f.node = p.node
       AND f.priority = 1
)
SELECT
    *,
    CASE
        WHEN detour IS NULL THEN ''isolated''
        WHEN extra_cost = 0 THEN ''redundant''
        ELSE ''rerouted''
    END AS failure_status,
    DENSE_RANK() OVER (
        ORDER BY affected_destinations DESC
    ) AS risk_rank
FROM report
ORDER BY distance, node;')
where id = 'd0000000-0000-4000-8000-000000000006';

update practice_contents
set code = replace(code,
    ')' || chr(10) || '' || chr(10) || 'SELECT' || chr(10) || '    first_idx,' || chr(10) || '    last_idx,' || chr(10) || '    width,' || chr(10) || '    total,' || chr(10) || '    length_rank' || chr(10) || 'FROM ordered' || chr(10) || 'ORDER BY length_rank, first_idx;',
    '),
compatible AS (
    SELECT
        a.first_idx AS start_a,
        a.last_idx AS end_a,
        b.first_idx AS start_b,
        b.last_idx AS end_b,
        a.width + b.width AS total_width,
        b.first_idx - a.last_idx - 1 AS gap
    FROM ordered a
    JOIN ordered b
        ON a.last_idx < b.first_idx
),
ranked_pairs AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY start_a, end_a
            ORDER BY total_width, gap, start_b
        ) AS pair_rank,
        DENSE_RANK() OVER (
            ORDER BY total_width, gap
        ) AS global_rank
    FROM compatible
),
coverage AS (
    SELECT
        s.idx,
        s.amount,
        COUNT(m.first_idx) AS overlap_count
    FROM samples s
    LEFT JOIN matches m
        ON s.idx BETWEEN m.first_idx AND m.last_idx
    GROUP BY s.idx, s.amount
),
interval_stats AS (
    SELECT
        m.first_idx,
        m.last_idx,
        MIN(c.amount) AS smallest,
        MAX(c.amount) AS largest,
        SUM(c.amount) AS checked_sum,
        MAX(c.overlap_count) AS peak_overlap,
        SUM(
            CASE
                WHEN c.overlap_count = 1 THEN 1
                ELSE 0
            END
        ) AS exclusive_positions
    FROM matches m
    JOIN coverage c
        ON c.idx BETWEEN m.first_idx AND m.last_idx
    GROUP BY m.first_idx, m.last_idx
),
report AS (
    SELECT
        o.first_idx,
        o.last_idx,
        o.width,
        o.total,
        o.length_rank,
        s.smallest,
        s.largest,
        s.peak_overlap,
        s.exclusive_positions,
        p.start_b AS next_start,
        p.end_b AS next_end,
        p.total_width,
        p.gap,
        p.global_rank
    FROM ordered o
    JOIN interval_stats s
        ON s.first_idx = o.first_idx
       AND s.last_idx = o.last_idx
    LEFT JOIN ranked_pairs p
        ON p.start_a = o.first_idx
       AND p.end_a = o.last_idx
       AND p.pair_rank = 1
    WHERE s.checked_sum = o.total
)
SELECT
    *,
    CASE
        WHEN global_rank = 1 THEN ''optimal pair''
        WHEN next_start IS NULL THEN ''single range''
        ELSE ''alternative pair''
    END AS classification
FROM report
ORDER BY length_rank, first_idx;')
where id = 'd0000001-0000-4000-8000-000000000006';

update practice_contents
set code = replace(code,
    ')' || chr(10) || '' || chr(10) || 'SELECT' || chr(10) || '    s.used,' || chr(10) || '    s.reward,' || chr(10) || '    TRIM(s.chosen) AS selected_items,' || chr(10) || '    14 - s.used AS free_space' || chr(10) || 'FROM states s' || chr(10) || 'JOIN frontier f' || chr(10) || '    ON f.used = s.used' || chr(10) || '   AND f.best_reward = s.reward' || chr(10) || 'WHERE f.previous_best IS NULL' || chr(10) || '   OR s.reward > f.previous_best' || chr(10) || 'ORDER BY s.reward DESC, s.used;',
    '),
efficient AS (
    SELECT
        s.used,
        s.reward,
        s.chosen
    FROM states s
    JOIN frontier f
        ON f.used = s.used
       AND f.best_reward = s.reward
    WHERE f.previous_best IS NULL
       OR s.reward > f.previous_best
),
budgets(limit_value) AS (
    SELECT 0
    UNION ALL
    SELECT limit_value + 1
    FROM budgets
    WHERE limit_value < 14
),
candidates AS (
    SELECT
        b.limit_value,
        e.used,
        e.reward,
        e.chosen,
        RANK() OVER (
            PARTITION BY b.limit_value
            ORDER BY e.reward DESC
        ) AS preference
    FROM budgets b
    JOIN efficient e
        ON e.used <= b.limit_value
),
winners AS (
    SELECT
        limit_value,
        used,
        reward,
        chosen,
        COUNT(*) OVER (
            PARTITION BY limit_value
        ) AS tie_count,
        ROW_NUMBER() OVER (
            PARTITION BY limit_value
            ORDER BY used, chosen
        ) AS selection
    FROM candidates
    WHERE preference = 1
),
decisions AS (
    SELECT
        limit_value,
        used,
        reward,
        chosen,
        tie_count,
        LAG(reward, 1, 0) OVER (
            ORDER BY limit_value
        ) AS prior_reward,
        LAG(chosen, 1, '''') OVER (
            ORDER BY limit_value
        ) AS prior_items
    FROM winners
    WHERE selection = 1
),
changes AS (
    SELECT
        d.limit_value,
        i.id,
        CASE
            WHEN d.chosen || '' '' LIKE ''% '' || i.id || '' %''
                THEN 1
            ELSE 0
        END AS present_now,
        CASE
            WHEN d.prior_items || '' '' LIKE ''% '' || i.id || '' %''
                THEN 1
            ELSE 0
        END AS present_before
    FROM decisions d
    CROSS JOIN items i
),
turnover AS (
    SELECT
        limit_value,
        SUM(ABS(present_now - present_before)) AS changes_made
    FROM changes
    GROUP BY limit_value
)
SELECT
    d.limit_value AS capacity,
    d.reward,
    d.reward - d.prior_reward AS marginal_gain,
    d.limit_value - d.used AS free_space,
    TRIM(d.chosen) AS selected_items,
    d.tie_count,
    t.changes_made
FROM decisions d
JOIN turnover t
    ON t.limit_value = d.limit_value
ORDER BY d.limit_value;')
where id = 'd0000002-0000-4000-8000-000000000006';

update practice_contents
set code = 'CREATE OR REPLACE FUNCTION lis_length(
    numbers integer[]
)
RETURNS integer
LANGUAGE plpgsql
IMMUTABLE STRICT
AS $lis$
DECLARE
    tails integer[] := ARRAY[]::integer[];
    item integer;
BEGIN
    FOREACH item IN ARRAY numbers LOOP
        IF item IS NULL THEN
            CONTINUE;
        END IF;

        DECLARE
            lo integer := 1;
            hi integer := cardinality(tails) + 1;
        BEGIN

            WHILE lo < hi LOOP
                DECLARE
                    mid integer := lo +
                        (hi - lo) / 2;
                BEGIN
                    IF tails[mid] < item THEN
                        lo := mid + 1;
                    ELSE
                        hi := mid;
                    END IF;
                END;
            END LOOP;

            IF lo > cardinality(tails) THEN
                tails := array_append(
                    tails,
                    item
                );
            ELSE
                tails[lo] := item;
            END IF;
        END;
    END LOOP;

    RETURN cardinality(
        tails
    );
END;
$lis$;'
where id = 'd0000004-0000-4000-8000-000000000006';
