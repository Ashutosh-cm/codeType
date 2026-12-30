insert into practice_contents values (
 '30000000-0000-4000-8000-000000000000',
 '00000000-0000-4000-8000-000000000000',
 'C++ Score Report', 'FUNCTION', 'HARD',
 'std::string summarizeScores(const std::vector<int>& scores) {
    if (scores.empty()) {
        return "No scores";
    }
    const auto size = scores.size();
    int minimum = 100;
    int maximum = 0;
    int passed = 0;
    int perfect = 0;
    long long total = 0;
    int frequencies[101] = {0};

    for (std::size_t i = 0; i < size; i++) {
        int score = scores[i];
        if (score < 0 || score > 100) {
            throw std::invalid_argument("Invalid score");
        }
        if (score < minimum) {
            minimum = score;
        }
        if (score > maximum) {
            maximum = score;
        }
        if (score >= 60) {
            passed++;
        }
        if (score == 100) {
            perfect++;
        }
        total += score;
        frequencies[score]++;
    }

    int mode = minimum;
    for (int i = minimum; i <= maximum; i++) {
        if (frequencies[i] > frequencies[mode]) {
            mode = i;
        }
    }
    double mean = (double) total / size;
    double rate = 100.0 * passed / size;
    std::ostringstream report;
    report << std::fixed << std::setprecision(2);
    report << "Mean: " << mean;
    report << ", minimum: " << minimum;
    report << ", maximum: " << maximum;
    report << ", mode: " << mode;
    report << ", pass rate: " << rate;
    report << ", perfect scores: " << perfect;
    return report.str();
}');

insert into practice_contents values (
 '30000000-0000-4000-8000-000000000002',
 '00000000-0000-4000-8000-000000000002',
 'Python Activity Summary', 'FUNCTION', 'HARD',
 'def summarize_activity(events):
    users = {}
    invalid = 0
    total_minutes = 0
    longest = 0

    for event in events:
        name = event.get("user", "").strip()
        minutes = event.get("minutes", 0)
        if not name:
            invalid += 1
            continue
        if not isinstance(minutes, int) or minutes <= 0:
            invalid += 1
            continue
        if name not in users:
            users[name] = {
                "sessions": 0,
                "minutes": 0,
                "longest": 0,
            }
        record = users[name]
        record["sessions"] += 1
        record["minutes"] += minutes
        record["longest"] = max(record["longest"], minutes)
        total_minutes += minutes
        longest = max(longest, minutes)

    ranking = []
    for name, record in users.items():
        sessions = record["sessions"]
        minutes = record["minutes"]
        average = minutes / sessions
        ranking.append({
            "user": name,
            "sessions": sessions,
            "minutes": minutes,
            "average": round(average, 2),
            "longest": record["longest"],
        })

    ranking.sort(key=lambda row: (-row["minutes"], row["user"]))
    for index, row in enumerate(ranking, start=1):
        row["rank"] = index

    return {
        "active_users": len(users),
        "total_minutes": total_minutes,
        "longest_session": longest,
        "invalid_events": invalid,
        "ranking": ranking,
    }');
insert into practice_contents values (
 '30000000-0000-4000-8000-000000000003',
 '00000000-0000-4000-8000-000000000003',
 'JavaScript Order Summary', 'FUNCTION', 'HARD',
 'function summarizeOrders(orders) {
    const totals = new Map();
    const counts = new Map();
    let revenue = 0;
    let accepted = 0;
    let rejected = 0;
    let largest = 0;

    for (const order of orders) {
        const name = order.product.trim();
        const price = order.price;
        const quantity = order.quantity;
        if (!name || !Number.isFinite(price) || price < 0) {
            rejected++;
            continue;
        }
        if (!Number.isInteger(quantity) || quantity < 1) {
            rejected++;
            continue;
        }
        const amount = quantity * price;
        const previous = totals.get(name) ?? 0;
        const units = counts.get(name) ?? 0;
        totals.set(name, previous + amount);
        counts.set(name, units + quantity);
        revenue += amount;
        accepted++;
        if (amount > largest) {
            largest = amount;
        }
    }

    const products = [];
    for (const [name, total] of totals) {
        const units = counts.get(name) ?? 0;
        products.push({
            name,
            units,
            total,
            average: units ? total / units : 0
        });
    }
    products.sort((a, b) => b.total - a.total);
    return {
        accepted,
        rejected,
        revenue,
        largest,
        average: accepted ? revenue / accepted : 0,
        products
    };
}');
insert into practice_contents values (
 '30000000-0000-4000-8000-000000000004',
 '00000000-0000-4000-8000-000000000004',
 'TypeScript Order Summary', 'FUNCTION', 'HARD',
 'function summarizeOrders(orders: ReadonlyArray<{
    product: string;
    price: number;
    quantity: number;
}>) {
    const totals = new Map<string, number>();
    const counts = new Map<string, number>();
    let revenue = 0;
    let accepted = 0;
    let rejected = 0;
    let largest = 0;

    for (const order of orders) {
        const name = order.product.trim();
        const price = order.price;
        const quantity = order.quantity;
        if (!name || !Number.isFinite(price) || price < 0) {
            rejected++;
            continue;
        }
        if (!Number.isInteger(quantity) || quantity < 1) {
            rejected++;
            continue;
        }
        const amount = quantity * price;
        const previous = totals.get(name) ?? 0;
        const units = counts.get(name) ?? 0;
        totals.set(name, previous + amount);
        counts.set(name, units + quantity);
        revenue += amount;
        accepted++;
        if (amount > largest) {
            largest = amount;
        }
    }

    const products = [];
    for (const [name, total] of totals) {
        const units = counts.get(name) ?? 0;
        products.push({
            name,
            units,
            total,
            average: units ? total / units : 0
        });
    }
    products.sort((a, b) => b.total - a.total);
    return {
        accepted,
        rejected,
        revenue,
        largest,
        average: accepted ? revenue / accepted : 0,
        products
    };
}');
insert into practice_contents values (
 '30000000-0000-4000-8000-000000000005',
 '00000000-0000-4000-8000-000000000005',
 'C Score Report', 'FUNCTION', 'HARD',
 'int summarize_scores(const int scores[], int size, char *out, int capacity) {
    if (!scores || !out || size <= 0 || capacity <= 0) {
        return -1;
    }
    int minimum = 100;
    int maximum = 0;
    int passed = 0;
    int perfect = 0;
    long long total = 0;
    int frequencies[101] = {0};

    for (int i = 0; i < size; i++) {
        int score = scores[i];
        if (score < 0 || score > 100) {
            return -1;
        }
        if (score < minimum) {
            minimum = score;
        }
        if (score > maximum) {
            maximum = score;
        }
        if (score >= 60) {
            passed++;
        }
        if (score == 100) {
            perfect++;
        }
        total += score;
        frequencies[score]++;
    }

    int mode = minimum;
    for (int i = minimum; i <= maximum; i++) {
        if (frequencies[i] > frequencies[mode]) {
            mode = i;
        }
    }
    double mean = (double) total / size;
    double rate = 100.0 * passed / size;
    int written = snprintf(
        out, capacity,
        "Mean %.2f, range %d-%d, mode %d, pass %.1f%%, perfect %d",
        mean, minimum, maximum, mode, rate, perfect
    );
    if (written < 0 || written >= capacity) {
        return -1;
    }
    return written;
}');
insert into practice_contents values (
 '30000000-0000-4000-8000-000000000006',
 '00000000-0000-4000-8000-000000000006',
 'SQL Monthly Sales', 'FUNCTION', 'HARD',
 'WITH valid_orders AS (
    SELECT
        order_id,
        customer_id,
        order_date,
        amount
    FROM orders
    WHERE status = ''completed''
      AND amount > 0
      AND customer_id IS NOT NULL
),
customer_totals AS (
    SELECT
        DATE_TRUNC(''month'', order_date) AS month_start,
        customer_id,
        COUNT(*) AS order_count,
        SUM(amount) AS revenue
    FROM valid_orders
    GROUP BY
        DATE_TRUNC(''month'', order_date),
        customer_id
),
monthly_totals AS (
    SELECT
        month_start,
        COUNT(*) AS active_customers,
        SUM(order_count) AS total_orders,
        SUM(revenue) AS total_revenue,
        MAX(revenue) AS top_customer_revenue
    FROM customer_totals
    GROUP BY month_start
),
comparison AS (
    SELECT
        month_start,
        active_customers,
        total_orders,
        total_revenue,
        top_customer_revenue,
        LAG(total_revenue) OVER (
            ORDER BY month_start
        ) AS previous_revenue
    FROM monthly_totals
)
SELECT
    month_start,
    active_customers,
    total_orders,
    total_revenue,
    top_customer_revenue,
    total_revenue - previous_revenue AS growth,
    total_revenue / NULLIF(total_orders, 0) AS average_order
FROM comparison
ORDER BY month_start;');
