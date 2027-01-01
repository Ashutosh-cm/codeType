-- Give each new target a distinct ID so historical assessments retain their original code.
update practice_contents set active = false
where active
  and substring(cast(id as varchar(36)), 1, 1) between '3' and '9'
  and substring(cast(id as varchar(36)), 2, 34) = '0000000-0000-4000-8000-00000000000'
  and substring(cast(id as varchar(36)), 36, 1) between '0' and '6';

insert into practice_contents (id, language_id, title, content_type, difficulty, code) values
('d0000000-0000-4000-8000-000000000000', '00000000-0000-4000-8000-000000000000',
 'C++ Prefix Sum Index', 'SNIPPET', 'HARD',
 '#include <iostream>
#include <vector>
#include <map>
using namespace std;

int main() {
    vector<int> values = {3, -2, 4, -1, 2, -3, 5, -2, 1, 3, -4, 6};
    map<int, int> first;
    for (int i = 1; i < static_cast<int>(values.size()); i++) {
        values[i] += values[i - 1];
    }
    first[0] = -1;

    // Count matches and retain the earliest index for each sum.
    int target = 5;
    int best = 0;
    int left = -1;
    int right = -1;
    map<int, int> counts;
    counts[0] = 1;
    int matches = 0;
    for (int i = 0; i < static_cast<int>(values.size()); i++) {
        int prefix = values[i];
        int needed = prefix - target;
        if (first.count(needed)) {
            int start = first[needed] + 1;
            int width = i - start + 1;
            matches += counts[needed];
            if (width > best) {
                best = width;
                left = start;
                right = i;
            }
        }
        if (!first.count(prefix)) {
            first[prefix] = i;
            counts[prefix] = 1;
        } else {
            int frequency = counts[prefix];
            counts[prefix] = frequency + 1;
        }
    }
    cout << "Matching ranges: " << matches << "\n";

    // Recover the original entries from consecutive prefix sums.
    if (best == 0) {
        cout << "No matching interval" << "\n";
    } else {
        cout << "Longest length: " << best << "\n";
        cout << "Start: " << left << "\n";
        cout << "End: " << right << "\n";
        int check = 0;
        for (int i = left; i < right + 1; i++) {
            int value = values[i];
            if (i > 0) {
                value -= values[i - 1];
            }
            check += value;
            cout << "Element: " << value << "\n";
        }
        if (check == target) {
            cout << "Range verified" << "\n";
        } else {
            cout << "Sum mismatch" << "\n";
        }
        int alternatives = matches - 1;
        cout << "Other ranges: " << alternatives << "\n";
    }
    return 0;
}'),

('d0000001-0000-4000-8000-000000000000', '00000000-0000-4000-8000-000000000000',
 'C++ Knapsack Trace', 'SNIPPET', 'HARD',
 '#include <iostream>
#include <vector>
using namespace std;

int main() {
    vector<int> weight = {2, 3, 4, 5, 7, 8};
    vector<int> value = {6, 8, 9, 13, 17, 19};
    for (int i = 0; i < static_cast<int>(weight.size()); i++) {
        if (weight[i] <= 0 || value[i] < 0) {
            cout << "Invalid item" << "\n";
            return 1;
        }
    }
    int capacity = 14;
    int n = static_cast<int>(weight.size());

    // Rows represent items and columns represent remaining capacity.
    vector<vector<int>> dp(n + 1, vector<int>(capacity + 1));
    for (int i = 1; i < n + 1; i++) {
        int cost = weight[i - 1];
        int gain = value[i - 1];
        for (int room = 0; room < capacity + 1; room++) {
            int skip = dp[i - 1][room];
            dp[i][room] = skip;
            if (cost > room) {
                continue;
            }
            int take = dp[i - 1][room - cost] + gain;
            if (take > skip) {
                dp[i][room] = take;
            }
        }
    }
    int optimum = dp[n][capacity];
    cout << "Best value: " << optimum << "\n";

    // Walk backwards through the optimal decisions.
    int remaining = capacity;
    int total = 0;
    int chosen = 0;
    for (int i = n; i >= 1; i--) {
        if (dp[i][remaining] == dp[i - 1][remaining]) {
            continue;
        }
        int index = i - 1;
        cout << "Take item: " << index << "\n";
        remaining -= weight[index];
        total += value[index];
        chosen += 1;
    }
    cout << "Items: " << chosen << "\n";
    cout << "Unused capacity: " << remaining << "\n";
    if (total == optimum) {
        cout << "Optimal packing verified" << "\n";
    }

    // Find the first capacity that reaches the same optimum.
    int smallest = capacity;
    for (int room = 0; room < capacity + 1; room++) {
        if (dp[n][room] == optimum) {
            smallest = room;
            break;
        }
    }
    cout << "Minimum capacity: " << smallest << "\n";
    for (int room = 1; room < capacity + 1; room++) {
        if (dp[n][room] > dp[n][room - 1]) {
            cout << "Improvement at: " << room << "\n";
            cout << "New value: " << dp[n][room] << "\n";
        }
    }
    return 0;
}'),

('d0000002-0000-4000-8000-000000000000', '00000000-0000-4000-8000-000000000000',
 'C++ Shortest Path Counts', 'SNIPPET', 'HARD',
 '#include <iostream>
#include <vector>
#include <queue>
using namespace std;

int main() {
    vector<int> edges = {0, 1, 0, 2, 1, 3, 2, 3, 2, 4, 3, 5, 4, 5, 5, 6};
    vector<vector<int>> graph(7, vector<int>(7));
    for (int i = 0; i < static_cast<int>(edges.size()); i += 2) {
        int a = edges[i];
        int b = edges[i + 1];
        graph[a][b] = 1;
        graph[b][a] = 1;
    }
    vector<int> distance(7);
    vector<int> parent(7);
    vector<int> paths(7);
    for (int i = 0; i < 7; i++) {
        distance[i] = -1;
        parent[i] = -1;
    }

    // Process vertices in order of distance from the source.
    queue<int> frontier;
    frontier.push(0);
    distance[0] = 0;
    paths[0] = 1;
    while (!frontier.empty()) {
        int node = frontier.front();
        frontier.pop();
        for (int nextNode = 0; nextNode < 7; nextNode++) {
            if (graph[node][nextNode] == 0) {
                continue;
            }
            int depth = distance[node] + 1;
            if (distance[nextNode] == -1) {
                distance[nextNode] = depth;
                parent[nextNode] = node;
                frontier.push(nextNode);
            }
            if (distance[nextNode] == depth) {
                paths[nextNode] += paths[node];
            }
        }
    }
    for (int i = 0; i < 7; i++) {
        cout << "Vertex: " << i << "\n";
        if (distance[i] < 0) {
            cout << "Unreachable" << "\n";
            continue;
        }
        cout << "Distance: " << distance[i] << "\n";
        cout << "Shortest paths: " << paths[i] << "\n";
    }

    // Follow one predecessor chain back to the source.
    int goal = 6;
    if (distance[goal] >= 0) {
        cout << "One path in reverse" << "\n";
        int current = goal;
        while (current != -1) {
            cout << "Visit: " << current << "\n";
            current = parent[current];
        }
        if (paths[goal] > 1) {
            cout << "Multiple shortest routes" << "\n";
        } else {
            cout << "Unique shortest route" << "\n";
        }
    }
    return 0;
}'),

('d0000003-0000-4000-8000-000000000000', '00000000-0000-4000-8000-000000000000',
 'C++ Palindrome Cuts', 'FUNCTION', 'HARD',
 'using namespace std;

int minCuts(const vector<int>& data) {
    // Return the minimum cuts for contiguous palindromic blocks.
    int n = static_cast<int>(data.size());
    if (n < 2) {
        return 0;
    }

    // Build the table from shorter intervals.
    vector<vector<int>> palindrome(n, vector<int>(n));
    for (int end = 0; end < n; end++) {
        for (int start = end; start >= 0; start--) {
            if (data[start] != data[end]) {
                continue;
            }
            if (end - start <= 1) {
                palindrome[start][end] = 1;
            } else {
                palindrome[start][end] = palindrome[start + 1][end - 1];
            }
        }
    }

    // Store the best partition and its predecessor for each prefix.
    vector<int> parts(n + 1);
    vector<int> previous(n + 1);
    for (int end = 1; end < n + 1; end++) {
        parts[end] = end;
        previous[end] = end - 1;
        for (int start = 0; start < end; start++) {
            if (palindrome[start][end - 1] == 0) {
                continue;
            }
            int candidate = parts[start] + 1;
            if (candidate < parts[end]) {
                parts[end] = candidate;
                previous[end] = start;
            }
            if (parts[end] == 1) {
                break;
            }
        }
    }

    // Trace the selected blocks and verify their symmetry.
    int cursor = n;
    int cuts = 0;
    while (cursor > 0) {
        int left = previous[cursor];
        int right = cursor - 1;
        while (left < right) {
            if (data[left] != data[right]) {
                return -1;
            }
            left += 1;
            right -= 1;
        }
        cursor = previous[cursor];
        if (cursor > 0) {
            cuts += 1;
        }
    }
    return cuts;
}'),

('d0000004-0000-4000-8000-000000000000', '00000000-0000-4000-8000-000000000000',
 'C++ Distinct Window', 'FUNCTION', 'HARD',
 'using namespace std;

int shortestCover(const vector<int>& data) {
    // Count the full input before shrinking candidate windows.
    map<int, int> needed;
    for (int i = 0; i < static_cast<int>(data.size()); i++) {
        int key = data[i];
        if (!needed.count(key)) {
            needed[key] = 0;
        }
        int total = needed[key];
        needed[key] = total + 1;
    }
    int n = static_cast<int>(data.size());
    if (n == 0) {
        return 0;
    }

    // Each distinct value must occur at least once.
    int missing = static_cast<int>(needed.size());
    int left = 0;
    int best = n;
    map<int, int> seen;
    for (int right = 0; right < n; right++) {
        int add = data[right];
        if (!seen.count(add)) {
            seen[add] = 0;
        }
        int count = seen[add];
        if (count == 0) {
            missing -= 1;
        }
        seen[add] = count + 1;
        if (missing > 0) {
            continue;
        }

        // Discard duplicate values from the left edge.
        while (left <= right) {
            int drop = data[left];
            int frequency = seen[drop];
            if (frequency == 1) {
                break;
            }
            seen[drop] = frequency - 1;
            left += 1;
        }
        int width = right - left + 1;
        if (width < best) {
            best = width;
        }

        // A globally unique value cannot be recovered later.
        int first = data[left];
        if (needed[first] == 1) {
            break;
        }
        seen[first] = 0;
        missing += 1;
        left += 1;
    }
    return best;
}'),

('d0000005-0000-4000-8000-000000000000', '00000000-0000-4000-8000-000000000000',
 'C++ Component Union', 'FUNCTION', 'HARD',
 'using namespace std;

int largestGroup(const vector<int>& data) {
    // Each entry joins its index to one other vertex.
    int n = static_cast<int>(data.size());
    vector<int> parent(n);
    for (int i = 0; i < n; i++) {
        parent[i] = i;
    }
    vector<int> sizes(n);
    for (int i = 0; i < n; i++) {
        sizes[i] = 1;
    }

    // Merge roots by size and compress paths during lookup.
    int best = 0;
    for (int i = 0; i < n; i++) {
        int a = i;
        int b = data[i];
        if (b < 0 || b >= n) {
            return -1;
        }
        while (parent[a] != a) {
            parent[a] = parent[parent[a]];
            a = parent[a];
        }
        while (parent[b] != b) {
            parent[b] = parent[parent[b]];
            b = parent[b];
        }
        if (a != b) {
            if (sizes[a] < sizes[b]) {
                int temp = a;
                a = b;
                b = temp;
            }
            parent[b] = a;
            sizes[a] += sizes[b];
            sizes[b] = 0;
        }
        if (sizes[a] > best) {
            best = sizes[a];
        }
    }

    // Check that root sizes account for every vertex.
    int total = 0;
    for (int i = 0; i < n; i++) {
        int root = i;
        while (parent[root] != root) {
            root = parent[root];
        }
        parent[i] = root;
        if (root == i) {
            total += sizes[root];
        } else {
            if (sizes[i] != 0) {
                return -1;
            }
        }
    }
    if (total != n) {
        return -1;
    }
    return best;
}'),

('d0000000-0000-4000-8000-000000000001', '00000000-0000-4000-8000-000000000001',
 'Java Prefix Sum Index', 'SNIPPET', 'HARD',
 'import java.util.*;

class Main {
    public static void main(String[] args) {
        int[] values = {3, -2, 4, -1, 2, -3, 5, -2, 1, 3, -4, 6};
        Map<Integer, Integer> first = new HashMap<>();
        for (int i = 1; i < values.length; i++) {
            values[i] += values[i - 1];
        }
        first.put(0, -1);

        // Count matches and retain the earliest index for each sum.
        int target = 5;
        int best = 0;
        int left = -1;
        int right = -1;
        Map<Integer, Integer> counts = new HashMap<>();
        counts.put(0, 1);
        int matches = 0;
        for (int i = 0; i < values.length; i++) {
            int prefix = values[i];
            int needed = prefix - target;
            if (first.containsKey(needed)) {
                int start = first.get(needed) + 1;
                int width = i - start + 1;
                matches += counts.get(needed);
                if (width > best) {
                    best = width;
                    left = start;
                    right = i;
                }
            }
            if (!first.containsKey(prefix)) {
                first.put(prefix, i);
                counts.put(prefix, 1);
            } else {
                int frequency = counts.get(prefix);
                counts.put(prefix, frequency + 1);
            }
        }
        System.out.println("Matching ranges: " + matches);

        // Recover the original entries from consecutive prefix sums.
        if (best == 0) {
            System.out.println("No matching interval");
        } else {
            System.out.println("Longest length: " + best);
            System.out.println("Start: " + left);
            System.out.println("End: " + right);
            int check = 0;
            for (int i = left; i < right + 1; i++) {
                int value = values[i];
                if (i > 0) {
                    value -= values[i - 1];
                }
                check += value;
                System.out.println("Element: " + value);
            }
            if (check == target) {
                System.out.println("Range verified");
            } else {
                System.out.println("Sum mismatch");
            }
            int alternatives = matches - 1;
            System.out.println("Other ranges: " + alternatives);
        }
    }
}'),

('d0000001-0000-4000-8000-000000000001', '00000000-0000-4000-8000-000000000001',
 'Java Knapsack Trace', 'SNIPPET', 'HARD',
 'import java.util.*;

class Main {
    public static void main(String[] args) {
        int[] weight = {2, 3, 4, 5, 7, 8};
        int[] value = {6, 8, 9, 13, 17, 19};
        for (int i = 0; i < weight.length; i++) {
            if (weight[i] <= 0 || value[i] < 0) {
                System.out.println("Invalid item");
                return;
            }
        }
        int capacity = 14;
        int n = weight.length;

        // Rows represent items and columns represent remaining capacity.
        int[][] dp = new int[n + 1][capacity + 1];
        for (int i = 1; i < n + 1; i++) {
            int cost = weight[i - 1];
            int gain = value[i - 1];
            for (int room = 0; room < capacity + 1; room++) {
                int skip = dp[i - 1][room];
                dp[i][room] = skip;
                if (cost > room) {
                    continue;
                }
                int take = dp[i - 1][room - cost] + gain;
                if (take > skip) {
                    dp[i][room] = take;
                }
            }
        }
        int optimum = dp[n][capacity];
        System.out.println("Best value: " + optimum);

        // Walk backwards through the optimal decisions.
        int remaining = capacity;
        int total = 0;
        int chosen = 0;
        for (int i = n; i >= 1; i--) {
            if (dp[i][remaining] == dp[i - 1][remaining]) {
                continue;
            }
            int index = i - 1;
            System.out.println("Take item: " + index);
            remaining -= weight[index];
            total += value[index];
            chosen += 1;
        }
        System.out.println("Items: " + chosen);
        System.out.println("Unused capacity: " + remaining);
        if (total == optimum) {
            System.out.println("Optimal packing verified");
        }

        // Find the first capacity that reaches the same optimum.
        int smallest = capacity;
        for (int room = 0; room < capacity + 1; room++) {
            if (dp[n][room] == optimum) {
                smallest = room;
                break;
            }
        }
        System.out.println("Minimum capacity: " + smallest);
        for (int room = 1; room < capacity + 1; room++) {
            if (dp[n][room] > dp[n][room - 1]) {
                System.out.println("Improvement at: " + room);
                System.out.println("New value: " + dp[n][room]);
            }
        }
    }
}'),

('d0000002-0000-4000-8000-000000000001', '00000000-0000-4000-8000-000000000001',
 'Java Shortest Path Counts', 'SNIPPET', 'HARD',
 'import java.util.*;

class Main {
    public static void main(String[] args) {
        int[] edges = {0, 1, 0, 2, 1, 3, 2, 3, 2, 4, 3, 5, 4, 5, 5, 6};
        int[][] graph = new int[7][7];
        for (int i = 0; i < edges.length; i += 2) {
            int a = edges[i];
            int b = edges[i + 1];
            graph[a][b] = 1;
            graph[b][a] = 1;
        }
        int[] distance = new int[7];
        int[] parent = new int[7];
        int[] paths = new int[7];
        for (int i = 0; i < 7; i++) {
            distance[i] = -1;
            parent[i] = -1;
        }

        // Process vertices in order of distance from the source.
        Queue<Integer> frontier = new ArrayDeque<>();
        frontier.add(0);
        distance[0] = 0;
        paths[0] = 1;
        while (!frontier.isEmpty()) {
            int node = frontier.remove();
            for (int nextNode = 0; nextNode < 7; nextNode++) {
                if (graph[node][nextNode] == 0) {
                    continue;
                }
                int depth = distance[node] + 1;
                if (distance[nextNode] == -1) {
                    distance[nextNode] = depth;
                    parent[nextNode] = node;
                    frontier.add(nextNode);
                }
                if (distance[nextNode] == depth) {
                    paths[nextNode] += paths[node];
                }
            }
        }
        for (int i = 0; i < 7; i++) {
            System.out.println("Vertex: " + i);
            if (distance[i] < 0) {
                System.out.println("Unreachable");
                continue;
            }
            System.out.println("Distance: " + distance[i]);
            System.out.println("Shortest paths: " + paths[i]);
        }

        // Follow one predecessor chain back to the source.
        int goal = 6;
        if (distance[goal] >= 0) {
            System.out.println("One path in reverse");
            int current = goal;
            while (current != -1) {
                System.out.println("Visit: " + current);
                current = parent[current];
            }
            if (paths[goal] > 1) {
                System.out.println("Multiple shortest routes");
            } else {
                System.out.println("Unique shortest route");
            }
        }
    }
}'),

('d0000003-0000-4000-8000-000000000001', '00000000-0000-4000-8000-000000000001',
 'Java Palindrome Cuts', 'FUNCTION', 'HARD',
 'static int minCuts(int[] data) {
    // Return the minimum cuts for contiguous palindromic blocks.
    int n = data.length;
    if (n < 2) {
        return 0;
    }

    // Build the table from shorter intervals.
    int[][] palindrome = new int[n][n];
    for (int end = 0; end < n; end++) {
        for (int start = end; start >= 0; start--) {
            if (data[start] != data[end]) {
                continue;
            }
            if (end - start <= 1) {
                palindrome[start][end] = 1;
            } else {
                palindrome[start][end] = palindrome[start + 1][end - 1];
            }
        }
    }

    // Store the best partition and its predecessor for each prefix.
    int[] parts = new int[n + 1];
    int[] previous = new int[n + 1];
    for (int end = 1; end < n + 1; end++) {
        parts[end] = end;
        previous[end] = end - 1;
        for (int start = 0; start < end; start++) {
            if (palindrome[start][end - 1] == 0) {
                continue;
            }
            int candidate = parts[start] + 1;
            if (candidate < parts[end]) {
                parts[end] = candidate;
                previous[end] = start;
            }
            if (parts[end] == 1) {
                break;
            }
        }
    }

    // Trace the selected blocks and verify their symmetry.
    int cursor = n;
    int cuts = 0;
    while (cursor > 0) {
        int left = previous[cursor];
        int right = cursor - 1;
        while (left < right) {
            if (data[left] != data[right]) {
                return -1;
            }
            left += 1;
            right -= 1;
        }
        cursor = previous[cursor];
        if (cursor > 0) {
            cuts += 1;
        }
    }
    return cuts;
}'),

('d0000004-0000-4000-8000-000000000001', '00000000-0000-4000-8000-000000000001',
 'Java Distinct Window', 'FUNCTION', 'HARD',
 'static int shortestCover(int[] data) {
    // Count the full input before shrinking candidate windows.
    Map<Integer, Integer> needed = new HashMap<>();
    for (int i = 0; i < data.length; i++) {
        int key = data[i];
        if (!needed.containsKey(key)) {
            needed.put(key, 0);
        }
        int total = needed.get(key);
        needed.put(key, total + 1);
    }
    int n = data.length;
    if (n == 0) {
        return 0;
    }

    // Each distinct value must occur at least once.
    int missing = needed.size();
    int left = 0;
    int best = n;
    Map<Integer, Integer> seen = new HashMap<>();
    for (int right = 0; right < n; right++) {
        int add = data[right];
        if (!seen.containsKey(add)) {
            seen.put(add, 0);
        }
        int count = seen.get(add);
        if (count == 0) {
            missing -= 1;
        }
        seen.put(add, count + 1);
        if (missing > 0) {
            continue;
        }

        // Discard duplicate values from the left edge.
        while (left <= right) {
            int drop = data[left];
            int frequency = seen.get(drop);
            if (frequency == 1) {
                break;
            }
            seen.put(drop, frequency - 1);
            left += 1;
        }
        int width = right - left + 1;
        if (width < best) {
            best = width;
        }

        // A globally unique value cannot be recovered later.
        int first = data[left];
        if (needed.get(first) == 1) {
            break;
        }
        seen.put(first, 0);
        missing += 1;
        left += 1;
    }
    return best;
}'),

('d0000005-0000-4000-8000-000000000001', '00000000-0000-4000-8000-000000000001',
 'Java Component Union', 'FUNCTION', 'HARD',
 'static int largestGroup(int[] data) {
    // Each entry joins its index to one other vertex.
    int n = data.length;
    int[] parent = new int[n];
    for (int i = 0; i < n; i++) {
        parent[i] = i;
    }
    int[] sizes = new int[n];
    for (int i = 0; i < n; i++) {
        sizes[i] = 1;
    }

    // Merge roots by size and compress paths during lookup.
    int best = 0;
    for (int i = 0; i < n; i++) {
        int a = i;
        int b = data[i];
        if (b < 0 || b >= n) {
            return -1;
        }
        while (parent[a] != a) {
            parent[a] = parent[parent[a]];
            a = parent[a];
        }
        while (parent[b] != b) {
            parent[b] = parent[parent[b]];
            b = parent[b];
        }
        if (a != b) {
            if (sizes[a] < sizes[b]) {
                int temp = a;
                a = b;
                b = temp;
            }
            parent[b] = a;
            sizes[a] += sizes[b];
            sizes[b] = 0;
        }
        if (sizes[a] > best) {
            best = sizes[a];
        }
    }

    // Check that root sizes account for every vertex.
    int total = 0;
    for (int i = 0; i < n; i++) {
        int root = i;
        while (parent[root] != root) {
            root = parent[root];
        }
        parent[i] = root;
        if (root == i) {
            total += sizes[root];
        } else {
            if (sizes[i] != 0) {
                return -1;
            }
        }
    }
    if (total != n) {
        return -1;
    }
    return best;
}'),

('d0000000-0000-4000-8000-000000000002', '00000000-0000-4000-8000-000000000002',
 'Python Prefix Sum Index', 'SNIPPET', 'HARD',
 'def main():
    values = [3, -2, 4, -1, 2, -3, 5, -2, 1, 3, -4, 6]
    first = {}
    for i in range(1, len(values)):
        values[i] += values[i - 1]
    first[0] = -1

    # Count matches and retain the earliest index for each sum.
    target = 5
    best = 0
    left = -1
    right = -1
    counts = {}
    counts[0] = 1
    matches = 0
    for i in range(0, len(values)):
        prefix = values[i]
        needed = prefix - target
        if needed in first:
            start = first[needed] + 1
            width = i - start + 1
            matches += counts[needed]
            if width > best:
                best = width
                left = start
                right = i
        if prefix not in first:
            first[prefix] = i
            counts[prefix] = 1
        else:
            frequency = counts[prefix]
            counts[prefix] = frequency + 1
    print("Matching ranges:", matches)

    # Recover the original entries from consecutive prefix sums.
    if best == 0:
        print("No matching interval")
    else:
        print("Longest length:", best)
        print("Start:", left)
        print("End:", right)
        check = 0
        for i in range(left, right + 1):
            value = values[i]
            if i > 0:
                value -= values[i - 1]
            check += value
            print("Element:", value)
        if check == target:
            print("Range verified")
        else:
            print("Sum mismatch")
        alternatives = matches - 1
        print("Other ranges:", alternatives)


if __name__ == "__main__":
    main()'),

('d0000001-0000-4000-8000-000000000002', '00000000-0000-4000-8000-000000000002',
 'Python Knapsack Trace', 'SNIPPET', 'HARD',
 'def main():
    weight = [2, 3, 4, 5, 7, 8]
    value = [6, 8, 9, 13, 17, 19]
    for i in range(0, len(weight)):
        if weight[i] <= 0 or value[i] < 0:
            print("Invalid item")
            return
    capacity = 14
    n = len(weight)

    # Rows represent items and columns represent remaining capacity.
    dp = [[0] * (capacity + 1) for _ in range(n + 1)]
    for i in range(1, n + 1):
        cost = weight[i - 1]
        gain = value[i - 1]
        for room in range(0, capacity + 1):
            skip = dp[i - 1][room]
            dp[i][room] = skip
            if cost > room:
                continue
            take = dp[i - 1][room - cost] + gain
            if take > skip:
                dp[i][room] = take
    optimum = dp[n][capacity]
    print("Best value:", optimum)

    # Walk backwards through the optimal decisions.
    remaining = capacity
    total = 0
    chosen = 0
    for i in range(n, 1 - 1, -1):
        if dp[i][remaining] == dp[i - 1][remaining]:
            continue
        index = i - 1
        print("Take item:", index)
        remaining -= weight[index]
        total += value[index]
        chosen += 1
    print("Items:", chosen)
    print("Unused capacity:", remaining)
    if total == optimum:
        print("Optimal packing verified")

    # Find the first capacity that reaches the same optimum.
    smallest = capacity
    for room in range(0, capacity + 1):
        if dp[n][room] == optimum:
            smallest = room
            break
    print("Minimum capacity:", smallest)
    for room in range(1, capacity + 1):
        if dp[n][room] > dp[n][room - 1]:
            print("Improvement at:", room)
            print("New value:", dp[n][room])


if __name__ == "__main__":
    main()'),

('d0000002-0000-4000-8000-000000000002', '00000000-0000-4000-8000-000000000002',
 'Python Shortest Path Counts', 'SNIPPET', 'HARD',
 'from collections import deque

def main():
    edges = [0, 1, 0, 2, 1, 3, 2, 3, 2, 4, 3, 5, 4, 5, 5, 6]
    graph = [[0] * (7) for _ in range(7)]
    for i in range(0, len(edges), 2):
        a = edges[i]
        b = edges[i + 1]
        graph[a][b] = 1
        graph[b][a] = 1
    distance = [0] * (7)
    parent = [0] * (7)
    paths = [0] * (7)
    for i in range(0, 7):
        distance[i] = -1
        parent[i] = -1

    # Process vertices in order of distance from the source.
    frontier = deque()
    frontier.append(0)
    distance[0] = 0
    paths[0] = 1
    while frontier:
        node = frontier.popleft()
        for nextNode in range(0, 7):
            if graph[node][nextNode] == 0:
                continue
            depth = distance[node] + 1
            if distance[nextNode] == -1:
                distance[nextNode] = depth
                parent[nextNode] = node
                frontier.append(nextNode)
            if distance[nextNode] == depth:
                paths[nextNode] += paths[node]
    for i in range(0, 7):
        print("Vertex:", i)
        if distance[i] < 0:
            print("Unreachable")
            continue
        print("Distance:", distance[i])
        print("Shortest paths:", paths[i])

    # Follow one predecessor chain back to the source.
    goal = 6
    if distance[goal] >= 0:
        print("One path in reverse")
        current = goal
        while current != -1:
            print("Visit:", current)
            current = parent[current]
        if paths[goal] > 1:
            print("Multiple shortest routes")
        else:
            print("Unique shortest route")


if __name__ == "__main__":
    main()'),

('d0000003-0000-4000-8000-000000000002', '00000000-0000-4000-8000-000000000002',
 'Python Palindrome Cuts', 'FUNCTION', 'HARD',
 'def minCuts(data):
    # Return the minimum cuts for contiguous palindromic blocks.
    n = len(data)
    if n < 2:
        return 0

    # Build the table from shorter intervals.
    palindrome = [[0] * (n) for _ in range(n)]
    for end in range(0, n):
        for start in range(end, 0 - 1, -1):
            if data[start] != data[end]:
                continue
            if end - start <= 1:
                palindrome[start][end] = 1
            else:
                palindrome[start][end] = palindrome[start + 1][end - 1]

    # Store the best partition and its predecessor for each prefix.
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

    # Trace the selected blocks and verify their symmetry.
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
    return cuts'),

('d0000004-0000-4000-8000-000000000002', '00000000-0000-4000-8000-000000000002',
 'Python Distinct Window', 'FUNCTION', 'HARD',
 'def shortestCover(data):
    # Count the full input before shrinking candidate windows.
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

    # Each distinct value must occur at least once.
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

        # Discard duplicate values from the left edge.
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

        # A globally unique value cannot be recovered later.
        first = data[left]
        if needed[first] == 1:
            break
        seen[first] = 0
        missing += 1
        left += 1
    return best'),

('d0000005-0000-4000-8000-000000000002', '00000000-0000-4000-8000-000000000002',
 'Python Component Union', 'FUNCTION', 'HARD',
 'def largestGroup(data):
    # Each entry joins its index to one other vertex.
    n = len(data)
    parent = [0] * (n)
    for i in range(0, n):
        parent[i] = i
    sizes = [0] * (n)
    for i in range(0, n):
        sizes[i] = 1

    # Merge roots by size and compress paths during lookup.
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

    # Check that root sizes account for every vertex.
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

    return best'),

('d0000000-0000-4000-8000-000000000003', '00000000-0000-4000-8000-000000000003',
 'JavaScript Prefix Sum Index', 'SNIPPET', 'HARD',
 'function main() {
    const values = [3, -2, 4, -1, 2, -3, 5, -2, 1, 3, -4, 6];
    const first = new Map();
    for (let i = 1; i < values.length; i++) {
        values[i] += values[i - 1];
    }
    first.set(0, -1);

    // Count matches and retain the earliest index for each sum.
    let target = 5;
    let best = 0;
    let left = -1;
    let right = -1;
    const counts = new Map();
    counts.set(0, 1);
    let matches = 0;
    for (let i = 0; i < values.length; i++) {
        let prefix = values[i];
        let needed = prefix - target;
        if (first.has(needed)) {
            let start = first.get(needed) + 1;
            let width = i - start + 1;
            matches += counts.get(needed);
            if (width > best) {
                best = width;
                left = start;
                right = i;
            }
        }
        if (!first.has(prefix)) {
            first.set(prefix, i);
            counts.set(prefix, 1);
        } else {
            let frequency = counts.get(prefix);
            counts.set(prefix, frequency + 1);
        }
    }
    console.log("Matching ranges: " + matches);

    // Recover the original entries from consecutive prefix sums.
    if (best == 0) {
        console.log("No matching interval");
    } else {
        console.log("Longest length: " + best);
        console.log("Start: " + left);
        console.log("End: " + right);
        let check = 0;
        for (let i = left; i < right + 1; i++) {
            let value = values[i];
            if (i > 0) {
                value -= values[i - 1];
            }
            check += value;
            console.log("Element: " + value);
        }
        if (check == target) {
            console.log("Range verified");
        } else {
            console.log("Sum mismatch");
        }
        let alternatives = matches - 1;
        console.log("Other ranges: " + alternatives);
    }
}

main();'),

('d0000001-0000-4000-8000-000000000003', '00000000-0000-4000-8000-000000000003',
 'JavaScript Knapsack Trace', 'SNIPPET', 'HARD',
 'function main() {
    const weight = [2, 3, 4, 5, 7, 8];
    const value = [6, 8, 9, 13, 17, 19];
    for (let i = 0; i < weight.length; i++) {
        if (weight[i] <= 0 || value[i] < 0) {
            console.log("Invalid item");
            return;
        }
    }
    let capacity = 14;
    let n = weight.length;

    // Rows represent items and columns represent remaining capacity.
    const dp = Array.from({ length: n + 1 }, () => Array(capacity + 1).fill(0));
    for (let i = 1; i < n + 1; i++) {
        let cost = weight[i - 1];
        let gain = value[i - 1];
        for (let room = 0; room < capacity + 1; room++) {
            let skip = dp[i - 1][room];
            dp[i][room] = skip;
            if (cost > room) {
                continue;
            }
            let take = dp[i - 1][room - cost] + gain;
            if (take > skip) {
                dp[i][room] = take;
            }
        }
    }
    let optimum = dp[n][capacity];
    console.log("Best value: " + optimum);

    // Walk backwards through the optimal decisions.
    let remaining = capacity;
    let total = 0;
    let chosen = 0;
    for (let i = n; i >= 1; i--) {
        if (dp[i][remaining] == dp[i - 1][remaining]) {
            continue;
        }
        let index = i - 1;
        console.log("Take item: " + index);
        remaining -= weight[index];
        total += value[index];
        chosen += 1;
    }
    console.log("Items: " + chosen);
    console.log("Unused capacity: " + remaining);
    if (total == optimum) {
        console.log("Optimal packing verified");
    }

    // Find the first capacity that reaches the same optimum.
    let smallest = capacity;
    for (let room = 0; room < capacity + 1; room++) {
        if (dp[n][room] == optimum) {
            smallest = room;
            break;
        }
    }
    console.log("Minimum capacity: " + smallest);
    for (let room = 1; room < capacity + 1; room++) {
        if (dp[n][room] > dp[n][room - 1]) {
            console.log("Improvement at: " + room);
            console.log("New value: " + dp[n][room]);
        }
    }
}

main();'),

('d0000002-0000-4000-8000-000000000003', '00000000-0000-4000-8000-000000000003',
 'JavaScript Shortest Path Counts', 'SNIPPET', 'HARD',
 'function main() {
    const edges = [0, 1, 0, 2, 1, 3, 2, 3, 2, 4, 3, 5, 4, 5, 5, 6];
    const graph = Array.from({ length: 7 }, () => Array(7).fill(0));
    for (let i = 0; i < edges.length; i += 2) {
        let a = edges[i];
        let b = edges[i + 1];
        graph[a][b] = 1;
        graph[b][a] = 1;
    }
    const distance = Array(7).fill(0);
    const parent = Array(7).fill(0);
    const paths = Array(7).fill(0);
    for (let i = 0; i < 7; i++) {
        distance[i] = -1;
        parent[i] = -1;
    }

    // Process vertices in order of distance from the source.
    const frontier = [];
    let head = 0;
    frontier.push(0);
    distance[0] = 0;
    paths[0] = 1;
    while (head < frontier.length) {
        let node = frontier[head++];
        for (let nextNode = 0; nextNode < 7; nextNode++) {
            if (graph[node][nextNode] == 0) {
                continue;
            }
            let depth = distance[node] + 1;
            if (distance[nextNode] == -1) {
                distance[nextNode] = depth;
                parent[nextNode] = node;
                frontier.push(nextNode);
            }
            if (distance[nextNode] == depth) {
                paths[nextNode] += paths[node];
            }
        }
    }
    for (let i = 0; i < 7; i++) {
        console.log("Vertex: " + i);
        if (distance[i] < 0) {
            console.log("Unreachable");
            continue;
        }
        console.log("Distance: " + distance[i]);
        console.log("Shortest paths: " + paths[i]);
    }

    // Follow one predecessor chain back to the source.
    let goal = 6;
    if (distance[goal] >= 0) {
        console.log("One path in reverse");
        let current = goal;
        while (current != -1) {
            console.log("Visit: " + current);
            current = parent[current];
        }
        if (paths[goal] > 1) {
            console.log("Multiple shortest routes");
        } else {
            console.log("Unique shortest route");
        }
    }
}

main();'),

('d0000003-0000-4000-8000-000000000003', '00000000-0000-4000-8000-000000000003',
 'JavaScript Palindrome Cuts', 'FUNCTION', 'HARD',
 'function minCuts(data) {
    // Return the minimum cuts for contiguous palindromic blocks.
    let n = data.length;
    if (n < 2) {
        return 0;
    }

    // Build the table from shorter intervals.
    const palindrome = Array.from({ length: n }, () => Array(n).fill(0));
    for (let end = 0; end < n; end++) {
        for (let start = end; start >= 0; start--) {
            if (data[start] != data[end]) {
                continue;
            }
            if (end - start <= 1) {
                palindrome[start][end] = 1;
            } else {
                palindrome[start][end] = palindrome[start + 1][end - 1];
            }
        }
    }

    // Store the best partition and its predecessor for each prefix.
    const parts = Array(n + 1).fill(0);
    const previous = Array(n + 1).fill(0);
    for (let end = 1; end < n + 1; end++) {
        parts[end] = end;
        previous[end] = end - 1;
        for (let start = 0; start < end; start++) {
            if (palindrome[start][end - 1] == 0) {
                continue;
            }
            let candidate = parts[start] + 1;
            if (candidate < parts[end]) {
                parts[end] = candidate;
                previous[end] = start;
            }
            if (parts[end] == 1) {
                break;
            }
        }
    }

    // Trace the selected blocks and verify their symmetry.
    let cursor = n;
    let cuts = 0;
    while (cursor > 0) {
        let left = previous[cursor];
        let right = cursor - 1;
        while (left < right) {
            if (data[left] != data[right]) {
                return -1;
            }
            left += 1;
            right -= 1;
        }
        cursor = previous[cursor];
        if (cursor > 0) {
            cuts += 1;
        }
    }
    return cuts;
}'),

('d0000004-0000-4000-8000-000000000003', '00000000-0000-4000-8000-000000000003',
 'JavaScript Distinct Window', 'FUNCTION', 'HARD',
 'function shortestCover(data) {
    // Count the full input before shrinking candidate windows.
    const needed = new Map();
    for (let i = 0; i < data.length; i++) {
        let key = data[i];
        if (!needed.has(key)) {
            needed.set(key, 0);
        }
        let total = needed.get(key);
        needed.set(key, total + 1);
    }
    let n = data.length;
    if (n == 0) {
        return 0;
    }

    // Each distinct value must occur at least once.
    let missing = needed.size;
    let left = 0;
    let best = n;
    const seen = new Map();
    for (let right = 0; right < n; right++) {
        let add = data[right];
        if (!seen.has(add)) {
            seen.set(add, 0);
        }
        let count = seen.get(add);
        if (count == 0) {
            missing -= 1;
        }
        seen.set(add, count + 1);
        if (missing > 0) {
            continue;
        }

        // Discard duplicate values from the left edge.
        while (left <= right) {
            let drop = data[left];
            let frequency = seen.get(drop);
            if (frequency == 1) {
                break;
            }
            seen.set(drop, frequency - 1);
            left += 1;
        }
        let width = right - left + 1;
        if (width < best) {
            best = width;
        }

        // A globally unique value cannot be recovered later.
        let first = data[left];
        if (needed.get(first) == 1) {
            break;
        }
        seen.set(first, 0);
        missing += 1;
        left += 1;
    }
    return best;
}'),

('d0000005-0000-4000-8000-000000000003', '00000000-0000-4000-8000-000000000003',
 'JavaScript Component Union', 'FUNCTION', 'HARD',
 'function largestGroup(data) {
    // Each entry joins its index to one other vertex.
    let n = data.length;
    const parent = Array(n).fill(0);
    for (let i = 0; i < n; i++) {
        parent[i] = i;
    }
    const sizes = Array(n).fill(0);
    for (let i = 0; i < n; i++) {
        sizes[i] = 1;
    }

    // Merge roots by size and compress paths during lookup.
    let best = 0;
    for (let i = 0; i < n; i++) {
        let a = i;
        let b = data[i];
        if (b < 0 || b >= n) {
            return -1;
        }
        while (parent[a] != a) {
            parent[a] = parent[parent[a]];
            a = parent[a];
        }
        while (parent[b] != b) {
            parent[b] = parent[parent[b]];
            b = parent[b];
        }
        if (a != b) {
            if (sizes[a] < sizes[b]) {
                let temp = a;
                a = b;
                b = temp;
            }
            parent[b] = a;
            sizes[a] += sizes[b];
            sizes[b] = 0;
        }
        if (sizes[a] > best) {
            best = sizes[a];
        }
    }

    // Check that root sizes account for every vertex.
    let total = 0;
    for (let i = 0; i < n; i++) {
        let root = i;
        while (parent[root] != root) {
            root = parent[root];
        }
        parent[i] = root;
        if (root == i) {
            total += sizes[root];
        } else {
            if (sizes[i] != 0) {
                return -1;
            }
        }
    }
    if (total != n) {
        return -1;
    }
    return best;
}'),

('d0000000-0000-4000-8000-000000000004', '00000000-0000-4000-8000-000000000004',
 'TypeScript Prefix Sum Index', 'SNIPPET', 'HARD',
 'function main(): void {
    const values = [3, -2, 4, -1, 2, -3, 5, -2, 1, 3, -4, 6];
    const first = new Map<number, number>();
    for (let i = 1; i < values.length; i++) {
        values[i] += values[i - 1];
    }
    first.set(0, -1);

    // Count matches and retain the earliest index for each sum.
    let target = 5;
    let best = 0;
    let left = -1;
    let right = -1;
    const counts = new Map<number, number>();
    counts.set(0, 1);
    let matches = 0;
    for (let i = 0; i < values.length; i++) {
        let prefix = values[i];
        let needed = prefix - target;
        if (first.has(needed)) {
            let start = first.get(needed)! + 1;
            let width = i - start + 1;
            matches += counts.get(needed)!;
            if (width > best) {
                best = width;
                left = start;
                right = i;
            }
        }
        if (!first.has(prefix)) {
            first.set(prefix, i);
            counts.set(prefix, 1);
        } else {
            let frequency = counts.get(prefix)!;
            counts.set(prefix, frequency + 1);
        }
    }
    console.log("Matching ranges: " + matches);

    // Recover the original entries from consecutive prefix sums.
    if (best == 0) {
        console.log("No matching interval");
    } else {
        console.log("Longest length: " + best);
        console.log("Start: " + left);
        console.log("End: " + right);
        let check = 0;
        for (let i = left; i < right + 1; i++) {
            let value = values[i];
            if (i > 0) {
                value -= values[i - 1];
            }
            check += value;
            console.log("Element: " + value);
        }
        if (check == target) {
            console.log("Range verified");
        } else {
            console.log("Sum mismatch");
        }
        let alternatives = matches - 1;
        console.log("Other ranges: " + alternatives);
    }
}

main();'),

('d0000001-0000-4000-8000-000000000004', '00000000-0000-4000-8000-000000000004',
 'TypeScript Knapsack Trace', 'SNIPPET', 'HARD',
 'function main(): void {
    const weight = [2, 3, 4, 5, 7, 8];
    const value = [6, 8, 9, 13, 17, 19];
    for (let i = 0; i < weight.length; i++) {
        if (weight[i] <= 0 || value[i] < 0) {
            console.log("Invalid item");
            return;
        }
    }
    let capacity = 14;
    let n = weight.length;

    // Rows represent items and columns represent remaining capacity.
    const dp = Array.from({ length: n + 1 }, () => Array<number>(capacity + 1).fill(0));
    for (let i = 1; i < n + 1; i++) {
        let cost = weight[i - 1];
        let gain = value[i - 1];
        for (let room = 0; room < capacity + 1; room++) {
            let skip = dp[i - 1][room];
            dp[i][room] = skip;
            if (cost > room) {
                continue;
            }
            let take = dp[i - 1][room - cost] + gain;
            if (take > skip) {
                dp[i][room] = take;
            }
        }
    }
    let optimum = dp[n][capacity];
    console.log("Best value: " + optimum);

    // Walk backwards through the optimal decisions.
    let remaining = capacity;
    let total = 0;
    let chosen = 0;
    for (let i = n; i >= 1; i--) {
        if (dp[i][remaining] == dp[i - 1][remaining]) {
            continue;
        }
        let index = i - 1;
        console.log("Take item: " + index);
        remaining -= weight[index];
        total += value[index];
        chosen += 1;
    }
    console.log("Items: " + chosen);
    console.log("Unused capacity: " + remaining);
    if (total == optimum) {
        console.log("Optimal packing verified");
    }

    // Find the first capacity that reaches the same optimum.
    let smallest = capacity;
    for (let room = 0; room < capacity + 1; room++) {
        if (dp[n][room] == optimum) {
            smallest = room;
            break;
        }
    }
    console.log("Minimum capacity: " + smallest);
    for (let room = 1; room < capacity + 1; room++) {
        if (dp[n][room] > dp[n][room - 1]) {
            console.log("Improvement at: " + room);
            console.log("New value: " + dp[n][room]);
        }
    }
}

main();'),

('d0000002-0000-4000-8000-000000000004', '00000000-0000-4000-8000-000000000004',
 'TypeScript Shortest Path Counts', 'SNIPPET', 'HARD',
 'function main(): void {
    const edges = [0, 1, 0, 2, 1, 3, 2, 3, 2, 4, 3, 5, 4, 5, 5, 6];
    const graph = Array.from({ length: 7 }, () => Array<number>(7).fill(0));
    for (let i = 0; i < edges.length; i += 2) {
        let a = edges[i];
        let b = edges[i + 1];
        graph[a][b] = 1;
        graph[b][a] = 1;
    }
    const distance = Array<number>(7).fill(0);
    const parent = Array<number>(7).fill(0);
    const paths = Array<number>(7).fill(0);
    for (let i = 0; i < 7; i++) {
        distance[i] = -1;
        parent[i] = -1;
    }

    // Process vertices in order of distance from the source.
    const frontier: number[] = [];
    let head = 0;
    frontier.push(0);
    distance[0] = 0;
    paths[0] = 1;
    while (head < frontier.length) {
        let node = frontier[head++];
        for (let nextNode = 0; nextNode < 7; nextNode++) {
            if (graph[node][nextNode] == 0) {
                continue;
            }
            let depth = distance[node] + 1;
            if (distance[nextNode] == -1) {
                distance[nextNode] = depth;
                parent[nextNode] = node;
                frontier.push(nextNode);
            }
            if (distance[nextNode] == depth) {
                paths[nextNode] += paths[node];
            }
        }
    }
    for (let i = 0; i < 7; i++) {
        console.log("Vertex: " + i);
        if (distance[i] < 0) {
            console.log("Unreachable");
            continue;
        }
        console.log("Distance: " + distance[i]);
        console.log("Shortest paths: " + paths[i]);
    }

    // Follow one predecessor chain back to the source.
    let goal = 6;
    if (distance[goal] >= 0) {
        console.log("One path in reverse");
        let current = goal;
        while (current != -1) {
            console.log("Visit: " + current);
            current = parent[current];
        }
        if (paths[goal] > 1) {
            console.log("Multiple shortest routes");
        } else {
            console.log("Unique shortest route");
        }
    }
}

main();'),

('d0000003-0000-4000-8000-000000000004', '00000000-0000-4000-8000-000000000004',
 'TypeScript Palindrome Cuts', 'FUNCTION', 'HARD',
 'function minCuts(data: number[]): number {
    // Return the minimum cuts for contiguous palindromic blocks.
    let n = data.length;
    if (n < 2) {
        return 0;
    }

    // Build the table from shorter intervals.
    const palindrome = Array.from({ length: n }, () => Array<number>(n).fill(0));
    for (let end = 0; end < n; end++) {
        for (let start = end; start >= 0; start--) {
            if (data[start] != data[end]) {
                continue;
            }
            if (end - start <= 1) {
                palindrome[start][end] = 1;
            } else {
                palindrome[start][end] = palindrome[start + 1][end - 1];
            }
        }
    }

    // Store the best partition and its predecessor for each prefix.
    const parts = Array<number>(n + 1).fill(0);
    const previous = Array<number>(n + 1).fill(0);
    for (let end = 1; end < n + 1; end++) {
        parts[end] = end;
        previous[end] = end - 1;
        for (let start = 0; start < end; start++) {
            if (palindrome[start][end - 1] == 0) {
                continue;
            }
            let candidate = parts[start] + 1;
            if (candidate < parts[end]) {
                parts[end] = candidate;
                previous[end] = start;
            }
            if (parts[end] == 1) {
                break;
            }
        }
    }

    // Trace the selected blocks and verify their symmetry.
    let cursor = n;
    let cuts = 0;
    while (cursor > 0) {
        let left = previous[cursor];
        let right = cursor - 1;
        while (left < right) {
            if (data[left] != data[right]) {
                return -1;
            }
            left += 1;
            right -= 1;
        }
        cursor = previous[cursor];
        if (cursor > 0) {
            cuts += 1;
        }
    }
    return cuts;
}'),

('d0000004-0000-4000-8000-000000000004', '00000000-0000-4000-8000-000000000004',
 'TypeScript Distinct Window', 'FUNCTION', 'HARD',
 'function shortestCover(data: number[]): number {
    // Count the full input before shrinking candidate windows.
    const needed = new Map<number, number>();
    for (let i = 0; i < data.length; i++) {
        let key = data[i];
        if (!needed.has(key)) {
            needed.set(key, 0);
        }
        let total = needed.get(key)!;
        needed.set(key, total + 1);
    }
    let n = data.length;
    if (n == 0) {
        return 0;
    }

    // Each distinct value must occur at least once.
    let missing = needed.size;
    let left = 0;
    let best = n;
    const seen = new Map<number, number>();
    for (let right = 0; right < n; right++) {
        let add = data[right];
        if (!seen.has(add)) {
            seen.set(add, 0);
        }
        let count = seen.get(add)!;
        if (count == 0) {
            missing -= 1;
        }
        seen.set(add, count + 1);
        if (missing > 0) {
            continue;
        }

        // Discard duplicate values from the left edge.
        while (left <= right) {
            let drop = data[left];
            let frequency = seen.get(drop)!;
            if (frequency == 1) {
                break;
            }
            seen.set(drop, frequency - 1);
            left += 1;
        }
        let width = right - left + 1;
        if (width < best) {
            best = width;
        }

        // A globally unique value cannot be recovered later.
        let first = data[left];
        if (needed.get(first)! == 1) {
            break;
        }
        seen.set(first, 0);
        missing += 1;
        left += 1;
    }
    return best;
}'),

('d0000005-0000-4000-8000-000000000004', '00000000-0000-4000-8000-000000000004',
 'TypeScript Component Union', 'FUNCTION', 'HARD',
 'function largestGroup(data: number[]): number {
    // Each entry joins its index to one other vertex.
    let n = data.length;
    const parent = Array<number>(n).fill(0);
    for (let i = 0; i < n; i++) {
        parent[i] = i;
    }
    const sizes = Array<number>(n).fill(0);
    for (let i = 0; i < n; i++) {
        sizes[i] = 1;
    }

    // Merge roots by size and compress paths during lookup.
    let best = 0;
    for (let i = 0; i < n; i++) {
        let a = i;
        let b = data[i];
        if (b < 0 || b >= n) {
            return -1;
        }
        while (parent[a] != a) {
            parent[a] = parent[parent[a]];
            a = parent[a];
        }
        while (parent[b] != b) {
            parent[b] = parent[parent[b]];
            b = parent[b];
        }
        if (a != b) {
            if (sizes[a] < sizes[b]) {
                let temp = a;
                a = b;
                b = temp;
            }
            parent[b] = a;
            sizes[a] += sizes[b];
            sizes[b] = 0;
        }
        if (sizes[a] > best) {
            best = sizes[a];
        }
    }

    // Check that root sizes account for every vertex.
    let total = 0;
    for (let i = 0; i < n; i++) {
        let root = i;
        while (parent[root] != root) {
            root = parent[root];
        }
        parent[i] = root;
        if (root == i) {
            total += sizes[root];
        } else {
            if (sizes[i] != 0) {
                return -1;
            }
        }
    }
    if (total != n) {
        return -1;
    }
    return best;
}'),

('d0000000-0000-4000-8000-000000000005', '00000000-0000-4000-8000-000000000005',
 'C Prefix Sum Index', 'SNIPPET', 'HARD',
 '#include <stdio.h>
#include <string.h>

int main(void) {
    int values[] = {3, -2, 4, -1, 2, -3, 5, -2, 1, 3, -4, 6};
    // Offset signed sums for this bounded data set.
    int first[256] = {0};
    for (int i = 1; i < (int)(sizeof(values) / sizeof(values[0])); i++) {
        values[i] += values[i - 1];
    }
    first[32] = -1;

    // Count matches and retain the earliest index for each sum.
    int target = 5;
    int best = 0;
    int left = -1;
    int right = -1;
    int counts[256] = {0};
    counts[32] = 1;
    int matches = 0;
    for (int i = 0; i < (int)(sizeof(values) / sizeof(values[0])); i++) {
        int prefix = values[i];
        int needed = prefix - target;
        if (counts[needed + 32] != 0) {
            int start = first[needed + 32] + 1;
            int width = i - start + 1;
            matches += counts[needed + 32];
            if (width > best) {
                best = width;
                left = start;
                right = i;
            }
        }
        if (counts[prefix + 32] == 0) {
            first[prefix + 32] = i;
            counts[prefix + 32] = 1;
        } else {
            int frequency = counts[prefix + 32];
            counts[prefix + 32] = frequency + 1;
        }
    }
    printf("Matching ranges: %d\n", matches);

    // Recover the original entries from consecutive prefix sums.
    if (best == 0) {
        printf("No matching interval\n");
    } else {
        printf("Longest length: %d\n", best);
        printf("Start: %d\n", left);
        printf("End: %d\n", right);
        int check = 0;
        for (int i = left; i < right + 1; i++) {
            int value = values[i];
            if (i > 0) {
                value -= values[i - 1];
            }
            check += value;
            printf("Element: %d\n", value);
        }
        if (check == target) {
            printf("Range verified\n");
        } else {
            printf("Sum mismatch\n");
        }
        int alternatives = matches - 1;
        printf("Other ranges: %d\n", alternatives);
    }
    return 0;
}'),

('d0000001-0000-4000-8000-000000000005', '00000000-0000-4000-8000-000000000005',
 'C Knapsack Trace', 'SNIPPET', 'HARD',
 '#include <stdio.h>
#include <string.h>

int main(void) {
    int weight[] = {2, 3, 4, 5, 7, 8};
    int value[] = {6, 8, 9, 13, 17, 19};
    for (int i = 0; i < (int)(sizeof(weight) / sizeof(weight[0])); i++) {
        if (weight[i] <= 0 || value[i] < 0) {
            printf("Invalid item\n");
            return 1;
        }
    }
    int capacity = 14;
    int n = (int)(sizeof(weight) / sizeof(weight[0]));

    // Rows represent items and columns represent remaining capacity.
    int dp[n + 1][capacity + 1];
    memset(dp, 0, sizeof(dp));
    for (int i = 1; i < n + 1; i++) {
        int cost = weight[i - 1];
        int gain = value[i - 1];
        for (int room = 0; room < capacity + 1; room++) {
            int skip = dp[i - 1][room];
            dp[i][room] = skip;
            if (cost > room) {
                continue;
            }
            int take = dp[i - 1][room - cost] + gain;
            if (take > skip) {
                dp[i][room] = take;
            }
        }
    }
    int optimum = dp[n][capacity];
    printf("Best value: %d\n", optimum);

    // Walk backwards through the optimal decisions.
    int remaining = capacity;
    int total = 0;
    int chosen = 0;
    for (int i = n; i >= 1; i--) {
        if (dp[i][remaining] == dp[i - 1][remaining]) {
            continue;
        }
        int index = i - 1;
        printf("Take item: %d\n", index);
        remaining -= weight[index];
        total += value[index];
        chosen += 1;
    }
    printf("Items: %d\n", chosen);
    printf("Unused capacity: %d\n", remaining);
    if (total == optimum) {
        printf("Optimal packing verified\n");
    }

    // Find the first capacity that reaches the same optimum.
    int smallest = capacity;
    for (int room = 0; room < capacity + 1; room++) {
        if (dp[n][room] == optimum) {
            smallest = room;
            break;
        }
    }
    printf("Minimum capacity: %d\n", smallest);
    for (int room = 1; room < capacity + 1; room++) {
        if (dp[n][room] > dp[n][room - 1]) {
            printf("Improvement at: %d\n", room);
            printf("New value: %d\n", dp[n][room]);
        }
    }
    return 0;
}'),

('d0000002-0000-4000-8000-000000000005', '00000000-0000-4000-8000-000000000005',
 'C Shortest Path Counts', 'SNIPPET', 'HARD',
 '#include <stdio.h>
#include <string.h>

int main(void) {
    int edges[] = {0, 1, 0, 2, 1, 3, 2, 3, 2, 4, 3, 5, 4, 5, 5, 6};
    int graph[7][7];
    memset(graph, 0, sizeof(graph));
    for (int i = 0; i < (int)(sizeof(edges) / sizeof(edges[0])); i += 2) {
        int a = edges[i];
        int b = edges[i + 1];
        graph[a][b] = 1;
        graph[b][a] = 1;
    }
    int distance[7];
    memset(distance, 0, sizeof(distance));
    int parent[7];
    memset(parent, 0, sizeof(parent));
    int paths[7];
    memset(paths, 0, sizeof(paths));
    for (int i = 0; i < 7; i++) {
        distance[i] = -1;
        parent[i] = -1;
    }

    // Process vertices in order of distance from the source.
    int frontier[7];
    int head = 0;
    int tail = 0;
    frontier[tail++] = 0;
    distance[0] = 0;
    paths[0] = 1;
    while (head < tail) {
        int node = frontier[head++];
        for (int nextNode = 0; nextNode < 7; nextNode++) {
            if (graph[node][nextNode] == 0) {
                continue;
            }
            int depth = distance[node] + 1;
            if (distance[nextNode] == -1) {
                distance[nextNode] = depth;
                parent[nextNode] = node;
                frontier[tail++] = nextNode;
            }
            if (distance[nextNode] == depth) {
                paths[nextNode] += paths[node];
            }
        }
    }
    for (int i = 0; i < 7; i++) {
        printf("Vertex: %d\n", i);
        if (distance[i] < 0) {
            printf("Unreachable\n");
            continue;
        }
        printf("Distance: %d\n", distance[i]);
        printf("Shortest paths: %d\n", paths[i]);
    }

    // Follow one predecessor chain back to the source.
    int goal = 6;
    if (distance[goal] >= 0) {
        printf("One path in reverse\n");
        int current = goal;
        while (current != -1) {
            printf("Visit: %d\n", current);
            current = parent[current];
        }
        if (paths[goal] > 1) {
            printf("Multiple shortest routes\n");
        } else {
            printf("Unique shortest route\n");
        }
    }
    return 0;
}'),

('d0000003-0000-4000-8000-000000000005', '00000000-0000-4000-8000-000000000005',
 'C Palindrome Cuts', 'FUNCTION', 'HARD',
 'int minCuts(const int data[], int length) {
    if (length <= 0) {
        return 0;
    }
    // Return the minimum cuts for contiguous palindromic blocks.
    int n = length;
    if (n < 2) {
        return 0;
    }

    // Build the table from shorter intervals.
    int palindrome[n][n];
    for (int row = 0; row < n; row++) {
        for (int col = 0; col < n; col++) {
            palindrome[row][col] = 0;
        }
    }
    for (int end = 0; end < n; end++) {
        for (int start = end; start >= 0; start--) {
            if (data[start] != data[end]) {
                continue;
            }
            if (end - start <= 1) {
                palindrome[start][end] = 1;
            } else {
                palindrome[start][end] = palindrome[start + 1][end - 1];
            }
        }
    }

    // Store the best partition and its predecessor for each prefix.
    int parts[n + 1];
    parts[0] = 0;
    int previous[n + 1];

    for (int end = 1; end < n + 1; end++) {
        parts[end] = end;
        previous[end] = end - 1;
        for (int start = 0; start < end; start++) {
            if (palindrome[start][end - 1] == 0) {
                continue;
            }
            int candidate = parts[start] + 1;
            if (candidate < parts[end]) {
                parts[end] = candidate;
                previous[end] = start;
            }
            if (parts[end] == 1) {
                break;
            }
        }
    }

    // Trace the selected blocks and verify their symmetry.
    int cursor = n;
    int cuts = 0;
    while (cursor > 0) {
        int left = previous[cursor];
        int right = cursor - 1;
        while (left < right) {
            if (data[left] != data[right]) {
                return -1;
            }
            left += 1;
            right -= 1;
        }
        cursor = previous[cursor];
        if (cursor > 0) {
            cuts += 1;
        }
    }
    return cuts;
}'),

('d0000004-0000-4000-8000-000000000005', '00000000-0000-4000-8000-000000000005',
 'C Distinct Window', 'FUNCTION', 'HARD',
 'int shortestCover(const int data[], int length) {
    if (length <= 0) {
        return 0;
    }
    // Values are byte codes in the range 0 to 255.
    int needed[256] = {0};
    for (int i = 0; i < length; i++) {
        if (data[i] < 0 || data[i] > 255) {
            return -1;
        }
        int key = data[i];
        if (needed[key] == 0) {
            needed[key] = 0;
        }
        int total = needed[key];
        needed[key] = total + 1;
    }
    int n = length;
    if (n == 0) {
        return 0;
    }

    // Each distinct value must occur at least once.
    int distinct = 0;
    for (int i = 0; i < 256; i++) {
        if (needed[i] > 0) {
            distinct++;
        }
    }
    int missing = distinct;
    int left = 0;
    int best = n;
    int seen[256] = {0};
    for (int right = 0; right < n; right++) {
        int add = data[right];
        if (seen[add] == 0) {
            seen[add] = 0;
        }
        int count = seen[add];
        if (count == 0) {
            missing -= 1;
        }
        seen[add] = count + 1;
        if (missing > 0) {
            continue;
        }

        // Discard duplicate values from the left edge.
        while (left <= right) {
            int drop = data[left];
            int frequency = seen[drop];
            if (frequency == 1) {
                break;
            }
            seen[drop] = frequency - 1;
            left += 1;
        }
        int width = right - left + 1;
        if (width < best) {
            best = width;
        }

        // A globally unique value cannot be recovered later.
        int first = data[left];
        if (needed[first] == 1) {
            break;
        }
        seen[first] = 0;
        missing += 1;
        left += 1;
    }
    return best;
}'),

('d0000005-0000-4000-8000-000000000005', '00000000-0000-4000-8000-000000000005',
 'C Component Union', 'FUNCTION', 'HARD',
 'int largestGroup(const int data[], int length) {
    if (length <= 0) {
        return 0;
    }
    // Each entry joins its index to one other vertex.
    int n = length;
    int parent[n];

    for (int i = 0; i < n; i++) {
        parent[i] = i;
    }
    int sizes[n];

    for (int i = 0; i < n; i++) {
        sizes[i] = 1;
    }

    // Merge roots by size and compress paths during lookup.
    int best = 0;
    for (int i = 0; i < n; i++) {
        int a = i;
        int b = data[i];
        if (b < 0 || b >= n) {
            return -1;
        }
        while (parent[a] != a) {
            parent[a] = parent[parent[a]];
            a = parent[a];
        }
        while (parent[b] != b) {
            parent[b] = parent[parent[b]];
            b = parent[b];
        }
        if (a != b) {
            if (sizes[a] < sizes[b]) {
                int temp = a;
                a = b;
                b = temp;
            }
            parent[b] = a;
            sizes[a] += sizes[b];
            sizes[b] = 0;
        }
        if (sizes[a] > best) {
            best = sizes[a];
        }
    }

    // Check that root sizes account for every vertex.
    int total = 0;
    for (int i = 0; i < n; i++) {
        int root = i;
        while (parent[root] != root) {
            root = parent[root];
        }
        parent[i] = root;
        if (root == i) {
            total += sizes[root];
        } else {
            if (sizes[i] != 0) {
                return -1;
            }
        }
    }
    if (total != n) {
        return -1;
    }
    return best;
}'),

('d0000000-0000-4000-8000-000000000006', '00000000-0000-4000-8000-000000000006',
 'SQL Route Search', 'SNIPPET', 'HARD',
 'WITH RECURSIVE edges(src, dst, cost) AS (
    VALUES
        (1, 2, 4),
        (1, 3, 2),
        (3, 2, 1),
        (2, 4, 3),
        (3, 4, 8),
        (4, 5, 2),
        (5, 3, 1),
        (2, 5, 7)
),

routes(node, path, distance, hops) AS (
    SELECT 1, ''/1/'', 0, 0
    UNION ALL
    SELECT
        e.dst,
        r.path || e.dst || ''/'',
        r.distance + e.cost,
        r.hops + 1
    FROM routes r
    JOIN edges e
        ON e.src = r.node
    WHERE r.path NOT LIKE ''%/'' || e.dst || ''/%''
),
ranked AS (
    SELECT
        node,
        path,
        distance,
        hops,
        ROW_NUMBER() OVER (
            PARTITION BY node
            ORDER BY distance, hops, path
        ) AS choice,
        COUNT(*) OVER (
            PARTITION BY node
        ) AS alternatives
    FROM routes
)

SELECT
    node AS destination,
    path AS cheapest_route,
    distance,
    hops,
    alternatives - 1 AS other_paths
FROM ranked
WHERE choice = 1
  AND node <> 1
ORDER BY distance, destination;'),

('d0000001-0000-4000-8000-000000000006', '00000000-0000-4000-8000-000000000006',
 'SQL Prefix Sum Join', 'SNIPPET', 'HARD',
 'WITH samples(idx, amount) AS (
    VALUES
        (1, 4),
        (2, -2),
        (3, 3),
        (4, 5),
        (5, -3),
        (6, 2),
        (7, 1),
        (8, -1)
),

prefixes AS (
    SELECT 0 AS idx, 0 AS balance
    UNION ALL
    SELECT
        idx,
        SUM(amount) OVER (
            ORDER BY idx
            ROWS BETWEEN UNBOUNDED PRECEDING
                AND CURRENT ROW
        )
    FROM samples
),
matches AS (
    SELECT
        a.idx + 1 AS first_idx,
        b.idx AS last_idx,
        b.idx - a.idx AS width,
        b.balance - a.balance AS total
    FROM prefixes a
    JOIN prefixes b
        ON b.balance = a.balance + 5
       AND b.idx > a.idx
),
ordered AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            ORDER BY width DESC
        ) AS length_rank
    FROM matches
)

SELECT
    first_idx,
    last_idx,
    width,
    total,
    length_rank
FROM ordered
ORDER BY length_rank, first_idx;'),

('d0000002-0000-4000-8000-000000000006', '00000000-0000-4000-8000-000000000006',
 'SQL Subset Packing', 'SNIPPET', 'HARD',
 'WITH RECURSIVE items(id, weight, gain) AS (
    VALUES
        (1, 2, 6),
        (2, 3, 8),
        (3, 4, 9),
        (4, 5, 13),
        (5, 7, 17),
        (6, 8, 19)
),

states(last_id, used, reward, chosen) AS (
    SELECT 0, 0, 0, ''''
    UNION ALL
    SELECT
        i.id,
        s.used + i.weight,
        s.reward + i.gain,
        s.chosen || '' '' || i.id
    FROM states s
    JOIN items i
        ON i.id > s.last_id
    WHERE s.used + i.weight <= 14
),
best AS (
    SELECT
        used,
        MAX(reward) AS best_reward
    FROM states
    GROUP BY used
),
frontier AS (
    SELECT
        used,
        best_reward,
        MAX(best_reward) OVER (
            ORDER BY used
            ROWS BETWEEN UNBOUNDED PRECEDING
                AND 1 PRECEDING
        ) AS previous_best
    FROM best
)

SELECT
    s.used,
    s.reward,
    TRIM(s.chosen) AS selected_items,
    14 - s.used AS free_space
FROM states s
JOIN frontier f
    ON f.used = s.used
   AND f.best_reward = s.reward
WHERE f.previous_best IS NULL
   OR s.reward > f.previous_best
ORDER BY s.reward DESC, s.used;'),

('d0000003-0000-4000-8000-000000000006', '00000000-0000-4000-8000-000000000006',
 'SQL Edit Distance', 'FUNCTION', 'HARD',
 'CREATE OR REPLACE FUNCTION edit_distance(
    source_text text,
    target_text text
)
RETURNS integer
LANGUAGE plpgsql
IMMUTABLE STRICT
AS $distance$
DECLARE
    previous_row integer[] := ARRAY[0];
    current_row integer[];
BEGIN
    FOR j IN 1..length(target_text) LOOP
        previous_row := array_append(previous_row, j);
    END LOOP;

    FOR i IN 1..length(source_text) LOOP
        current_row := ARRAY[i];
        FOR j IN 1..length(target_text) LOOP
            DECLARE
                penalty integer;
                best integer;
            BEGIN
                IF substr(source_text, i, 1)
                    = substr(target_text, j, 1) THEN
                    penalty := 0;
                ELSE
                    penalty := 1;
                END IF;

                best := LEAST(
                    previous_row[j + 1] + 1,
                    current_row[j] + 1,
                    previous_row[j] + penalty
                );
                current_row := array_append(
                    current_row,
                    best
                );
            END;
        END LOOP;

        -- Only the last completed row is needed.
        previous_row := current_row;
    END LOOP;

    RETURN previous_row[
        length(target_text) + 1
    ];
END;
$distance$;'),

('d0000004-0000-4000-8000-000000000006', '00000000-0000-4000-8000-000000000006',
 'SQL Increasing Subsequence', 'FUNCTION', 'HARD',
 'CREATE OR REPLACE FUNCTION lis_length(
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
    -- Track one tail for each subsequence length.
    FOREACH item IN ARRAY numbers LOOP
        IF item IS NULL THEN
            CONTINUE;
        END IF;

        -- Find the first tail at least as large as item.
        DECLARE
            lo integer := 1;
            hi integer := cardinality(tails) + 1;
        BEGIN
            WHILE lo < hi LOOP
                DECLARE
                    mid integer := lo + (hi - lo) / 2;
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
                -- Keep the smallest possible ending.
                tails[lo] := item;
            END IF;
        END;
    END LOOP;

    -- Equal values replace a tail and do not extend it.
    RETURN cardinality(tails);
END;
$lis$;'),

('d0000005-0000-4000-8000-000000000006', '00000000-0000-4000-8000-000000000006',
 'SQL Coin Change', 'FUNCTION', 'HARD',
 'CREATE OR REPLACE FUNCTION minimum_coins(
    denominations integer[],
    target integer
)
RETURNS integer
LANGUAGE plpgsql
IMMUTABLE STRICT
AS $coins$
DECLARE
    best integer[] := ARRAY[0];
    coin integer;
BEGIN
    IF target < 0 THEN
        RETURN -1;
    END IF;

    FOR amount IN 1..target LOOP
        best := array_append(best, target + 1);
    END LOOP;

    FOREACH coin IN ARRAY denominations LOOP
        IF coin IS NULL OR coin <= 0 THEN
            CONTINUE;
        END IF;

        IF coin > target THEN
            CONTINUE;
        END IF;

        -- Ascending amounts allow repeated use of a coin.
        FOR amount IN coin..target LOOP
            DECLARE
                previous_cost integer;
            BEGIN
                previous_cost := best[amount - coin + 1];
                IF previous_cost < best[amount + 1] THEN
                    best[amount + 1] := LEAST(
                        best[amount + 1],
                        previous_cost + 1
                    );
                END IF;
            END;
        END LOOP;
    END LOOP;

    IF best[target + 1] > target THEN
        RETURN -1;
    END IF;

    RETURN best[target + 1];
END;
$coins$;');
