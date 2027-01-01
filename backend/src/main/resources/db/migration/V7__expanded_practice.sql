-- Preserve original IDs and content for saved assessments.
alter table practice_contents add column active boolean default true not null;
update practice_contents set active = false
where cast(id as varchar(36)) like '10000000-0000-4000-8000-00000000000_'
   or cast(id as varchar(36)) like '20000000-0000-4000-8000-00000000000_'
   or id = '30000000-0000-4000-8000-000000000006';

insert into practice_contents (id, language_id, title, content_type, difficulty, code) values
('40000000-0000-4000-8000-000000000000', '00000000-0000-4000-8000-000000000000',
 'C++ Ticket Queue', 'SNIPPET', 'MEDIUM',
 '#include <iostream>
#include <vector>

int main() {
    std::vector<int> arrivals = {6, 3, 14, 0, 7, 19, 8, 2, 0, 11, 5, 9};
    int size = static_cast<int>(arrivals.size());
    int capacity = 8;
    int waiting = 0;
    int served = 0;
    int received = 0;
    int peak = 0;
    int peakHour = 0;
    int busy = 0;
    int idle = 0;
    int overtime = 0;
    int streak = 0;
    int longest = 0;
    for (int hour = 0; hour < size; hour++) {
        int incoming = arrivals[hour];
        received += incoming;
        waiting += incoming;
        int available = capacity;
        if (hour == 5) {
            available = 4;
        }
        if (waiting >= available) {
            served += available;
            waiting -= available;
            busy += 1;
        } else {
            idle += available - waiting;
            served += waiting;
            waiting = 0;
        }
        if (waiting > peak) {
            peak = waiting;
            peakHour = hour + 1;
        }
        if (waiting > 0) {
            streak += 1;
            if (streak > longest) {
                longest = streak;
            }
        } else {
            streak = 0;
        }
    }
    int pending = waiting;
    while (pending > 0) {
        pending -= capacity;
        overtime += 1;
    }
    std::cout << "Received: " << received << "\n";
    std::cout << "Served: " << served << "\n";
    std::cout << "Pending: " << waiting << "\n";
    std::cout << "Busiest hour: " << peakHour << "\n";
    std::cout << "Peak queue: " << peak << "\n";
    std::cout << "Busy hours: " << busy << "\n";
    std::cout << "Idle slots: " << idle << "\n";
    std::cout << "Longest backlog: " << longest << "\n";
    std::cout << "Extra hours: " << overtime << "\n";
    if (overtime > 0) {
        std::cout << "Extend the shift" << "\n";
    } else {
        std::cout << "All tickets resolved" << "\n";
    }
    return 0;
}'),

('50000000-0000-4000-8000-000000000000', '00000000-0000-4000-8000-000000000000',
 'C++ Trail Planner', 'SNIPPET', 'MEDIUM',
 '#include <iostream>
#include <vector>

int main() {
    std::vector<int> heights = {120, 150, 172, 160, 143, 192, 228, 204, 170, 135, 119, 125};
    int size = static_cast<int>(heights.size());
    int highest = heights[0];
    int lowest = heights[0];
    int ascent = 0;
    int descent = 0;
    int climb = 0;
    int best = 0;
    int summit = 0;
    int steep = 0;
    int flat = 0;
    int uphill = 0;
    int downhill = 0;
    int effort = 0;
    for (int i = 1; i < size; i++) {
        int height = heights[i];
        int change = height - heights[i - 1];
        effort += 5;
        if (height > highest) {
            highest = height;
            summit = i;
        }
        if (height < lowest) {
            lowest = height;
        }
        if (change > 0) {
            ascent += change;
            uphill += 1;
            climb += change;
            effort += change;
            if (climb > best) {
                best = climb;
            }
        } else {
            climb = 0;
            if (change == 0) {
                flat += 1;
            } else {
                descent -= change;
                downhill += 1;
            }
        }
        if (change > 30 || change < -30) {
            steep += 1;
        }
    }
    int span = highest - lowest;
    int net = ascent - descent;
    std::cout << "Summit stop: " << summit << "\n";
    std::cout << "Highest: " << highest << "\n";
    std::cout << "Elevation range: " << span << "\n";
    std::cout << "Total ascent: " << ascent << "\n";
    std::cout << "Total descent: " << descent << "\n";
    std::cout << "Net change: " << net << "\n";
    std::cout << "Longest climb: " << best << "\n";
    std::cout << "Steep sections: " << steep << "\n";
    std::cout << "Uphill: " << uphill << "\n";
    std::cout << "Downhill: " << downhill << "\n";
    std::cout << "Level: " << flat << "\n";
    std::cout << "Effort: " << effort << "\n";
    if (effort > 200) {
        std::cout << "Pack extra water" << "\n";
    } else {
        std::cout << "Standard route" << "\n";
    }
    return 0;
}'),

('60000000-0000-4000-8000-000000000000', '00000000-0000-4000-8000-000000000000',
 'C++ Parcel Packing', 'SNIPPET', 'MEDIUM',
 '#include <iostream>
#include <vector>

int main() {
    std::vector<int> weights = {7, 4, 5, 10, 22, 0, 8, 3, 2, 14, 1, 6};
    int size = static_cast<int>(weights.size());
    int limit = 15;
    int boxes = 0;
    int packed = 0;
    int rejected = 0;
    int total = 0;
    int current = 0;
    int lightest = limit;
    int heaviest = 0;
    int full = 0;
    int waste = 0;
    for (int i = 0; i < size; i++) {
        int weight = weights[i];
        if (weight <= 0 || weight > limit) {
            rejected += 1;
            continue;
        }
        if (current + weight > limit) {
            waste += limit - current;
            boxes += 1;
            current = 0;
        }
        current += weight;
        total += weight;
        packed += 1;
        if (weight < lightest) {
            lightest = weight;
        }
        if (weight > heaviest) {
            heaviest = weight;
        }
        if (current == limit) {
            full += 1;
            boxes += 1;
            current = 0;
        }
    }
    if (current > 0) {
        waste += limit - current;
        boxes += 1;
    }
    if (packed == 0) {
        lightest = 0;
    }
    int capacity = boxes * limit;
    int unused = capacity - total;
    std::cout << "Packed: " << packed << "\n";
    std::cout << "Rejected: " << rejected << "\n";
    std::cout << "Boxes: " << boxes << "\n";
    std::cout << "Full boxes: " << full << "\n";
    std::cout << "Total weight: " << total << "\n";
    std::cout << "Lightest: " << lightest << "\n";
    std::cout << "Heaviest: " << heaviest << "\n";
    std::cout << "Empty space: " << waste << "\n";
    if (unused != waste) {
        std::cout << "Check packing totals" << "\n";
    } else {
        std::cout << "Packing verified" << "\n";
    }
    if (rejected > 0) {
        std::cout << "Review rejected parcels" << "\n";
    } else {
        std::cout << "Ready to ship" << "\n";
    }
    return 0;
}'),

('70000000-0000-4000-8000-000000000000', '00000000-0000-4000-8000-000000000000',
 'C++ Battery Reserve', 'FUNCTION', 'HARD',
 'int batteryReserve(const std::vector<int>& changes) {
    int size = static_cast<int>(changes.size());
    if (size == 0) {
        return 0;
    }
    int capacity = 100;
    int charge = 50;
    int reserve = 15;
    int lost = 0;
    int shortage = 0;
    int lowHours = 0;
    int longest = 0;
    int streak = 0;
    int recoveries = 0;
    for (int i = 0; i < size; i++) {
        int delta = changes[i];
        if (delta > capacity || delta < -capacity) {
            return -1;
        }
        int previous = charge;
        charge += delta;
        if (charge > capacity) {
            lost += charge - capacity;
            charge = capacity;
        }
        if (charge < 0) {
            shortage -= charge;
            charge = 0;
        }
        if (charge < reserve) {
            lowHours += 1;
            streak += 1;
            if (streak > longest) {
                longest = streak;
            }
        } else {
            streak = 0;
            if (previous < reserve) {
                recoveries += 1;
            }
        }
    }
    int score = 100;
    if (shortage > 0) {
        score -= 25;
        if (shortage >= capacity) {
            score -= 15;
        }
    }
    if (lost > capacity) {
        score -= 5;
    }
    if (longest >= 3) {
        score -= 10;
    }
    if (charge < reserve) {
        score -= 10;
    }
    int penalty = lowHours * 3;
    if (penalty > 40) {
        penalty = 40;
    }
    score -= penalty;
    score += recoveries;
    if (score < 0) {
        return 0;
    }
    if (score > 100) {
        return 100;
    }
    return score;
}'),

('80000000-0000-4000-8000-000000000000', '00000000-0000-4000-8000-000000000000',
 'C++ Trading Window', 'FUNCTION', 'HARD',
 'int tradingWindow(const std::vector<int>& prices) {
    int size = static_cast<int>(prices.size());
    if (size < 2) {
        return 0;
    }
    if (prices[0] <= 0) {
        return -1;
    }
    int fee = 2;
    int minimum = prices[0];
    int buy = 0;
    int best = 0;
    int duration = 0;
    int previous = minimum;
    int losses = 0;
    for (int day = 1; day < size; day++) {
        int price = prices[day];
        if (price <= 0) {
            return -1;
        }
        if (price < previous) {
            losses += 1;
        } else {
            losses = 0;
        }
        previous = price;
        if (price <= minimum) {
            minimum = price;
            buy = day;
            continue;
        }
        if (losses >= 3) {
            minimum = price;
            buy = day;
            continue;
        }
        int held = day - buy;
        int gross = price - minimum;
        int cost = fee;
        if (held > 5) {
            cost += 1;
        }
        if (held > 10) {
            cost += 2;
        }
        int profit = gross - cost;
        if (profit <= 0) {
            continue;
        }
        if (profit > best) {
            best = profit;
            duration = held;
            continue;
        }
        if (profit == best && held < duration) {
            duration = held;
        }
    }
    if (best == 0) {
        return 0;
    }
    int bonus = 0;
    if (duration == 1) {
        bonus = 2;
    } else {
        if (duration <= 3) {
            bonus = 1;
        }
    }
    return best + bonus;
}'),

('40000000-0000-4000-8000-000000000001', '00000000-0000-4000-8000-000000000001',
 'Java Ticket Queue', 'SNIPPET', 'MEDIUM',
 'class Main {
    public static void main(String[] args) {
        int[] arrivals = {6, 3, 14, 0, 7, 19, 8, 2, 0, 11, 5, 9};
        int size = arrivals.length;
        int capacity = 8;
        int waiting = 0;
        int served = 0;
        int received = 0;
        int peak = 0;
        int peakHour = 0;
        int busy = 0;
        int idle = 0;
        int overtime = 0;
        int streak = 0;
        int longest = 0;
        for (int hour = 0; hour < size; hour++) {
            int incoming = arrivals[hour];
            received += incoming;
            waiting += incoming;
            int available = capacity;
            if (hour == 5) {
                available = 4;
            }
            if (waiting >= available) {
                served += available;
                waiting -= available;
                busy += 1;
            } else {
                idle += available - waiting;
                served += waiting;
                waiting = 0;
            }
            if (waiting > peak) {
                peak = waiting;
                peakHour = hour + 1;
            }
            if (waiting > 0) {
                streak += 1;
                if (streak > longest) {
                    longest = streak;
                }
            } else {
                streak = 0;
            }
        }
        int pending = waiting;
        while (pending > 0) {
            pending -= capacity;
            overtime += 1;
        }
        System.out.println("Received: " + received);
        System.out.println("Served: " + served);
        System.out.println("Pending: " + waiting);
        System.out.println("Busiest hour: " + peakHour);
        System.out.println("Peak queue: " + peak);
        System.out.println("Busy hours: " + busy);
        System.out.println("Idle slots: " + idle);
        System.out.println("Longest backlog: " + longest);
        System.out.println("Extra hours: " + overtime);
        if (overtime > 0) {
            System.out.println("Extend the shift");
        } else {
            System.out.println("All tickets resolved");
        }
    }
}'),

('50000000-0000-4000-8000-000000000001', '00000000-0000-4000-8000-000000000001',
 'Java Trail Planner', 'SNIPPET', 'MEDIUM',
 'class Main {
    public static void main(String[] args) {
        int[] heights = {120, 150, 172, 160, 143, 192, 228, 204, 170, 135, 119, 125};
        int size = heights.length;
        int highest = heights[0];
        int lowest = heights[0];
        int ascent = 0;
        int descent = 0;
        int climb = 0;
        int best = 0;
        int summit = 0;
        int steep = 0;
        int flat = 0;
        int uphill = 0;
        int downhill = 0;
        int effort = 0;
        for (int i = 1; i < size; i++) {
            int height = heights[i];
            int change = height - heights[i - 1];
            effort += 5;
            if (height > highest) {
                highest = height;
                summit = i;
            }
            if (height < lowest) {
                lowest = height;
            }
            if (change > 0) {
                ascent += change;
                uphill += 1;
                climb += change;
                effort += change;
                if (climb > best) {
                    best = climb;
                }
            } else {
                climb = 0;
                if (change == 0) {
                    flat += 1;
                } else {
                    descent -= change;
                    downhill += 1;
                }
            }
            if (change > 30 || change < -30) {
                steep += 1;
            }
        }
        int span = highest - lowest;
        int net = ascent - descent;
        System.out.println("Summit stop: " + summit);
        System.out.println("Highest: " + highest);
        System.out.println("Elevation range: " + span);
        System.out.println("Total ascent: " + ascent);
        System.out.println("Total descent: " + descent);
        System.out.println("Net change: " + net);
        System.out.println("Longest climb: " + best);
        System.out.println("Steep sections: " + steep);
        System.out.println("Uphill: " + uphill);
        System.out.println("Downhill: " + downhill);
        System.out.println("Level: " + flat);
        System.out.println("Effort: " + effort);
        if (effort > 200) {
            System.out.println("Pack extra water");
        } else {
            System.out.println("Standard route");
        }
    }
}'),

('60000000-0000-4000-8000-000000000001', '00000000-0000-4000-8000-000000000001',
 'Java Parcel Packing', 'SNIPPET', 'MEDIUM',
 'class Main {
    public static void main(String[] args) {
        int[] weights = {7, 4, 5, 10, 22, 0, 8, 3, 2, 14, 1, 6};
        int size = weights.length;
        int limit = 15;
        int boxes = 0;
        int packed = 0;
        int rejected = 0;
        int total = 0;
        int current = 0;
        int lightest = limit;
        int heaviest = 0;
        int full = 0;
        int waste = 0;
        for (int i = 0; i < size; i++) {
            int weight = weights[i];
            if (weight <= 0 || weight > limit) {
                rejected += 1;
                continue;
            }
            if (current + weight > limit) {
                waste += limit - current;
                boxes += 1;
                current = 0;
            }
            current += weight;
            total += weight;
            packed += 1;
            if (weight < lightest) {
                lightest = weight;
            }
            if (weight > heaviest) {
                heaviest = weight;
            }
            if (current == limit) {
                full += 1;
                boxes += 1;
                current = 0;
            }
        }
        if (current > 0) {
            waste += limit - current;
            boxes += 1;
        }
        if (packed == 0) {
            lightest = 0;
        }
        int capacity = boxes * limit;
        int unused = capacity - total;
        System.out.println("Packed: " + packed);
        System.out.println("Rejected: " + rejected);
        System.out.println("Boxes: " + boxes);
        System.out.println("Full boxes: " + full);
        System.out.println("Total weight: " + total);
        System.out.println("Lightest: " + lightest);
        System.out.println("Heaviest: " + heaviest);
        System.out.println("Empty space: " + waste);
        if (unused != waste) {
            System.out.println("Check packing totals");
        } else {
            System.out.println("Packing verified");
        }
        if (rejected > 0) {
            System.out.println("Review rejected parcels");
        } else {
            System.out.println("Ready to ship");
        }
    }
}'),

('70000000-0000-4000-8000-000000000001', '00000000-0000-4000-8000-000000000001',
 'Java Battery Reserve', 'FUNCTION', 'HARD',
 'static int batteryReserve(int[] changes) {
    int size = changes.length;
    if (size == 0) {
        return 0;
    }
    int capacity = 100;
    int charge = 50;
    int reserve = 15;
    int lost = 0;
    int shortage = 0;
    int lowHours = 0;
    int longest = 0;
    int streak = 0;
    int recoveries = 0;
    for (int i = 0; i < size; i++) {
        int delta = changes[i];
        if (delta > capacity || delta < -capacity) {
            return -1;
        }
        int previous = charge;
        charge += delta;
        if (charge > capacity) {
            lost += charge - capacity;
            charge = capacity;
        }
        if (charge < 0) {
            shortage -= charge;
            charge = 0;
        }
        if (charge < reserve) {
            lowHours += 1;
            streak += 1;
            if (streak > longest) {
                longest = streak;
            }
        } else {
            streak = 0;
            if (previous < reserve) {
                recoveries += 1;
            }
        }
    }
    int score = 100;
    if (shortage > 0) {
        score -= 25;
        if (shortage >= capacity) {
            score -= 15;
        }
    }
    if (lost > capacity) {
        score -= 5;
    }
    if (longest >= 3) {
        score -= 10;
    }
    if (charge < reserve) {
        score -= 10;
    }
    int penalty = lowHours * 3;
    if (penalty > 40) {
        penalty = 40;
    }
    score -= penalty;
    score += recoveries;
    if (score < 0) {
        return 0;
    }
    if (score > 100) {
        return 100;
    }
    return score;
}'),

('80000000-0000-4000-8000-000000000001', '00000000-0000-4000-8000-000000000001',
 'Java Trading Window', 'FUNCTION', 'HARD',
 'static int tradingWindow(int[] prices) {
    int size = prices.length;
    if (size < 2) {
        return 0;
    }
    if (prices[0] <= 0) {
        return -1;
    }
    int fee = 2;
    int minimum = prices[0];
    int buy = 0;
    int best = 0;
    int duration = 0;
    int previous = minimum;
    int losses = 0;
    for (int day = 1; day < size; day++) {
        int price = prices[day];
        if (price <= 0) {
            return -1;
        }
        if (price < previous) {
            losses += 1;
        } else {
            losses = 0;
        }
        previous = price;
        if (price <= minimum) {
            minimum = price;
            buy = day;
            continue;
        }
        if (losses >= 3) {
            minimum = price;
            buy = day;
            continue;
        }
        int held = day - buy;
        int gross = price - minimum;
        int cost = fee;
        if (held > 5) {
            cost += 1;
        }
        if (held > 10) {
            cost += 2;
        }
        int profit = gross - cost;
        if (profit <= 0) {
            continue;
        }
        if (profit > best) {
            best = profit;
            duration = held;
            continue;
        }
        if (profit == best && held < duration) {
            duration = held;
        }
    }
    if (best == 0) {
        return 0;
    }
    int bonus = 0;
    if (duration == 1) {
        bonus = 2;
    } else {
        if (duration <= 3) {
            bonus = 1;
        }
    }
    return best + bonus;
}'),

('40000000-0000-4000-8000-000000000002', '00000000-0000-4000-8000-000000000002',
 'Python Ticket Queue', 'SNIPPET', 'MEDIUM',
 'def main():
    arrivals = [6, 3, 14, 0, 7, 19, 8, 2, 0, 11, 5, 9]
    size = len(arrivals)
    capacity = 8
    waiting = 0
    served = 0
    received = 0
    peak = 0
    peakHour = 0
    busy = 0
    idle = 0
    overtime = 0
    streak = 0
    longest = 0
    for hour in range(size):
        incoming = arrivals[hour]
        received += incoming
        waiting += incoming
        available = capacity
        if hour == 5:
            available = 4
        if waiting >= available:
            served += available
            waiting -= available
            busy += 1
        else:
            idle += available - waiting
            served += waiting
            waiting = 0
        if waiting > peak:
            peak = waiting
            peakHour = hour + 1
        if waiting > 0:
            streak += 1
            if streak > longest:
                longest = streak
        else:
            streak = 0
    pending = waiting
    while pending > 0:
        pending -= capacity
        overtime += 1
    print("Received:", received)
    print("Served:", served)
    print("Pending:", waiting)
    print("Busiest hour:", peakHour)
    print("Peak queue:", peak)
    print("Busy hours:", busy)
    print("Idle slots:", idle)
    print("Longest backlog:", longest)
    print("Extra hours:", overtime)
    if overtime > 0:
        print("Extend the shift")
    else:
        print("All tickets resolved")


if __name__ == "__main__":
    main()'),

('50000000-0000-4000-8000-000000000002', '00000000-0000-4000-8000-000000000002',
 'Python Trail Planner', 'SNIPPET', 'MEDIUM',
 'def main():
    heights = [120, 150, 172, 160, 143, 192, 228, 204, 170, 135, 119, 125]
    size = len(heights)
    highest = heights[0]
    lowest = heights[0]
    ascent = 0
    descent = 0
    climb = 0
    best = 0
    summit = 0
    steep = 0
    flat = 0
    uphill = 0
    downhill = 0
    effort = 0
    for i in range(1,size):
        height = heights[i]
        change = height - heights[i - 1]
        effort += 5
        if height > highest:
            highest = height
            summit = i
        if height < lowest:
            lowest = height
        if change > 0:
            ascent += change
            uphill += 1
            climb += change
            effort += change
            if climb > best:
                best = climb
        else:
            climb = 0
            if change == 0:
                flat += 1
            else:
                descent -= change
                downhill += 1
        if change > 30 or change < -30:
            steep += 1
    span = highest - lowest
    net = ascent - descent
    print("Summit stop:", summit)
    print("Highest:", highest)
    print("Elevation range:", span)
    print("Total ascent:", ascent)
    print("Total descent:", descent)
    print("Net change:", net)
    print("Longest climb:", best)
    print("Steep sections:", steep)
    print("Uphill:", uphill)
    print("Downhill:", downhill)
    print("Level:", flat)
    print("Effort:", effort)
    if effort > 200:
        print("Pack extra water")
    else:
        print("Standard route")


if __name__ == "__main__":
    main()'),

('60000000-0000-4000-8000-000000000002', '00000000-0000-4000-8000-000000000002',
 'Python Parcel Packing', 'SNIPPET', 'MEDIUM',
 'def main():
    weights = [7, 4, 5, 10, 22, 0, 8, 3, 2, 14, 1, 6]
    size = len(weights)
    limit = 15
    boxes = 0
    packed = 0
    rejected = 0
    total = 0
    current = 0
    lightest = limit
    heaviest = 0
    full = 0
    waste = 0
    for i in range(size):
        weight = weights[i]
        if weight <= 0 or weight > limit:
            rejected += 1
            continue
        if current + weight > limit:
            waste += limit - current
            boxes += 1
            current = 0
        current += weight
        total += weight
        packed += 1
        if weight < lightest:
            lightest = weight
        if weight > heaviest:
            heaviest = weight
        if current == limit:
            full += 1
            boxes += 1
            current = 0
    if current > 0:
        waste += limit - current
        boxes += 1
    if packed == 0:
        lightest = 0
    capacity = boxes * limit
    unused = capacity - total
    print("Packed:", packed)
    print("Rejected:", rejected)
    print("Boxes:", boxes)
    print("Full boxes:", full)
    print("Total weight:", total)
    print("Lightest:", lightest)
    print("Heaviest:", heaviest)
    print("Empty space:", waste)
    if unused != waste:
        print("Check packing totals")
    else:
        print("Packing verified")
    if rejected > 0:
        print("Review rejected parcels")
    else:
        print("Ready to ship")


if __name__ == "__main__":
    main()'),

('70000000-0000-4000-8000-000000000002', '00000000-0000-4000-8000-000000000002',
 'Python Battery Reserve', 'FUNCTION', 'HARD',
 'def batteryReserve(changes):
    size = len(changes)
    if size == 0:
        return 0
    capacity = 100
    charge = 50
    reserve = 15
    lost = 0
    shortage = 0
    lowHours = 0
    longest = 0
    streak = 0
    recoveries = 0
    for i in range(size):
        delta = changes[i]
        if delta > capacity or delta < -capacity:
            return -1
        previous = charge
        charge += delta
        if charge > capacity:
            lost += charge - capacity
            charge = capacity
        if charge < 0:
            shortage -= charge
            charge = 0
        if charge < reserve:
            lowHours += 1
            streak += 1
            if streak > longest:
                longest = streak
        else:
            streak = 0
            if previous < reserve:
                recoveries += 1
    score = 100
    if shortage > 0:
        score -= 25
        if shortage >= capacity:
            score -= 15
    if lost > capacity:
        score -= 5
    if longest >= 3:
        score -= 10
    if charge < reserve:
        score -= 10
    penalty = lowHours * 3
    if penalty > 40:
        penalty = 40
    score -= penalty
    score += recoveries
    if score < 0:
        return 0
    if score > 100:
        return 100
    return score'),

('80000000-0000-4000-8000-000000000002', '00000000-0000-4000-8000-000000000002',
 'Python Trading Window', 'FUNCTION', 'HARD',
 'def tradingWindow(prices):
    size = len(prices)
    if size < 2:
        return 0
    if prices[0] <= 0:
        return -1
    fee = 2
    minimum = prices[0]
    buy = 0
    best = 0
    duration = 0
    previous = minimum
    losses = 0
    for day in range(1,size):
        price = prices[day]
        if price <= 0:
            return -1
        if price < previous:
            losses += 1
        else:
            losses = 0
        previous = price
        if price <= minimum:
            minimum = price
            buy = day
            continue
        if losses >= 3:
            minimum = price
            buy = day
            continue
        held = day - buy
        gross = price - minimum
        cost = fee
        if held > 5:
            cost += 1
        if held > 10:
            cost += 2
        profit = gross - cost
        if profit <= 0:
            continue
        if profit > best:
            best = profit
            duration = held
            continue
        if profit == best and held < duration:
            duration = held
    if best == 0:
        return 0
    bonus = 0
    if duration == 1:
        bonus = 2
    else:
        if duration <= 3:
            bonus = 1
    return best + bonus'),

('40000000-0000-4000-8000-000000000003', '00000000-0000-4000-8000-000000000003',
 'JavaScript Ticket Queue', 'SNIPPET', 'MEDIUM',
 'function main() {
    const arrivals = [6, 3, 14, 0, 7, 19, 8, 2, 0, 11, 5, 9];
    const size = arrivals.length;
    let capacity = 8;
    let waiting = 0;
    let served = 0;
    let received = 0;
    let peak = 0;
    let peakHour = 0;
    let busy = 0;
    let idle = 0;
    let overtime = 0;
    let streak = 0;
    let longest = 0;
    for (let hour = 0; hour < size; hour++) {
        let incoming = arrivals[hour];
        received += incoming;
        waiting += incoming;
        let available = capacity;
        if (hour == 5) {
            available = 4;
        }
        if (waiting >= available) {
            served += available;
            waiting -= available;
            busy += 1;
        } else {
            idle += available - waiting;
            served += waiting;
            waiting = 0;
        }
        if (waiting > peak) {
            peak = waiting;
            peakHour = hour + 1;
        }
        if (waiting > 0) {
            streak += 1;
            if (streak > longest) {
                longest = streak;
            }
        } else {
            streak = 0;
        }
    }
    let pending = waiting;
    while (pending > 0) {
        pending -= capacity;
        overtime += 1;
    }
    console.log("Received: " + received);
    console.log("Served: " + served);
    console.log("Pending: " + waiting);
    console.log("Busiest hour: " + peakHour);
    console.log("Peak queue: " + peak);
    console.log("Busy hours: " + busy);
    console.log("Idle slots: " + idle);
    console.log("Longest backlog: " + longest);
    console.log("Extra hours: " + overtime);
    if (overtime > 0) {
        console.log("Extend the shift");
    } else {
        console.log("All tickets resolved");
    }
}

main();'),

('50000000-0000-4000-8000-000000000003', '00000000-0000-4000-8000-000000000003',
 'JavaScript Trail Planner', 'SNIPPET', 'MEDIUM',
 'function main() {
    const heights = [120, 150, 172, 160, 143, 192, 228, 204, 170, 135, 119, 125];
    const size = heights.length;
    let highest = heights[0];
    let lowest = heights[0];
    let ascent = 0;
    let descent = 0;
    let climb = 0;
    let best = 0;
    let summit = 0;
    let steep = 0;
    let flat = 0;
    let uphill = 0;
    let downhill = 0;
    let effort = 0;
    for (let i = 1; i < size; i++) {
        let height = heights[i];
        let change = height - heights[i - 1];
        effort += 5;
        if (height > highest) {
            highest = height;
            summit = i;
        }
        if (height < lowest) {
            lowest = height;
        }
        if (change > 0) {
            ascent += change;
            uphill += 1;
            climb += change;
            effort += change;
            if (climb > best) {
                best = climb;
            }
        } else {
            climb = 0;
            if (change == 0) {
                flat += 1;
            } else {
                descent -= change;
                downhill += 1;
            }
        }
        if (change > 30 || change < -30) {
            steep += 1;
        }
    }
    let span = highest - lowest;
    let net = ascent - descent;
    console.log("Summit stop: " + summit);
    console.log("Highest: " + highest);
    console.log("Elevation range: " + span);
    console.log("Total ascent: " + ascent);
    console.log("Total descent: " + descent);
    console.log("Net change: " + net);
    console.log("Longest climb: " + best);
    console.log("Steep sections: " + steep);
    console.log("Uphill: " + uphill);
    console.log("Downhill: " + downhill);
    console.log("Level: " + flat);
    console.log("Effort: " + effort);
    if (effort > 200) {
        console.log("Pack extra water");
    } else {
        console.log("Standard route");
    }
}

main();'),

('60000000-0000-4000-8000-000000000003', '00000000-0000-4000-8000-000000000003',
 'JavaScript Parcel Packing', 'SNIPPET', 'MEDIUM',
 'function main() {
    const weights = [7, 4, 5, 10, 22, 0, 8, 3, 2, 14, 1, 6];
    const size = weights.length;
    let limit = 15;
    let boxes = 0;
    let packed = 0;
    let rejected = 0;
    let total = 0;
    let current = 0;
    let lightest = limit;
    let heaviest = 0;
    let full = 0;
    let waste = 0;
    for (let i = 0; i < size; i++) {
        let weight = weights[i];
        if (weight <= 0 || weight > limit) {
            rejected += 1;
            continue;
        }
        if (current + weight > limit) {
            waste += limit - current;
            boxes += 1;
            current = 0;
        }
        current += weight;
        total += weight;
        packed += 1;
        if (weight < lightest) {
            lightest = weight;
        }
        if (weight > heaviest) {
            heaviest = weight;
        }
        if (current == limit) {
            full += 1;
            boxes += 1;
            current = 0;
        }
    }
    if (current > 0) {
        waste += limit - current;
        boxes += 1;
    }
    if (packed == 0) {
        lightest = 0;
    }
    let capacity = boxes * limit;
    let unused = capacity - total;
    console.log("Packed: " + packed);
    console.log("Rejected: " + rejected);
    console.log("Boxes: " + boxes);
    console.log("Full boxes: " + full);
    console.log("Total weight: " + total);
    console.log("Lightest: " + lightest);
    console.log("Heaviest: " + heaviest);
    console.log("Empty space: " + waste);
    if (unused != waste) {
        console.log("Check packing totals");
    } else {
        console.log("Packing verified");
    }
    if (rejected > 0) {
        console.log("Review rejected parcels");
    } else {
        console.log("Ready to ship");
    }
}

main();'),

('70000000-0000-4000-8000-000000000003', '00000000-0000-4000-8000-000000000003',
 'JavaScript Battery Reserve', 'FUNCTION', 'HARD',
 'function batteryReserve(changes) {
    const size = changes.length;
    if (size == 0) {
        return 0;
    }
    let capacity = 100;
    let charge = 50;
    let reserve = 15;
    let lost = 0;
    let shortage = 0;
    let lowHours = 0;
    let longest = 0;
    let streak = 0;
    let recoveries = 0;
    for (let i = 0; i < size; i++) {
        let delta = changes[i];
        if (delta > capacity || delta < -capacity) {
            return -1;
        }
        let previous = charge;
        charge += delta;
        if (charge > capacity) {
            lost += charge - capacity;
            charge = capacity;
        }
        if (charge < 0) {
            shortage -= charge;
            charge = 0;
        }
        if (charge < reserve) {
            lowHours += 1;
            streak += 1;
            if (streak > longest) {
                longest = streak;
            }
        } else {
            streak = 0;
            if (previous < reserve) {
                recoveries += 1;
            }
        }
    }
    let score = 100;
    if (shortage > 0) {
        score -= 25;
        if (shortage >= capacity) {
            score -= 15;
        }
    }
    if (lost > capacity) {
        score -= 5;
    }
    if (longest >= 3) {
        score -= 10;
    }
    if (charge < reserve) {
        score -= 10;
    }
    let penalty = lowHours * 3;
    if (penalty > 40) {
        penalty = 40;
    }
    score -= penalty;
    score += recoveries;
    if (score < 0) {
        return 0;
    }
    if (score > 100) {
        return 100;
    }
    return score;
}'),

('80000000-0000-4000-8000-000000000003', '00000000-0000-4000-8000-000000000003',
 'JavaScript Trading Window', 'FUNCTION', 'HARD',
 'function tradingWindow(prices) {
    const size = prices.length;
    if (size < 2) {
        return 0;
    }
    if (prices[0] <= 0) {
        return -1;
    }
    let fee = 2;
    let minimum = prices[0];
    let buy = 0;
    let best = 0;
    let duration = 0;
    let previous = minimum;
    let losses = 0;
    for (let day = 1; day < size; day++) {
        let price = prices[day];
        if (price <= 0) {
            return -1;
        }
        if (price < previous) {
            losses += 1;
        } else {
            losses = 0;
        }
        previous = price;
        if (price <= minimum) {
            minimum = price;
            buy = day;
            continue;
        }
        if (losses >= 3) {
            minimum = price;
            buy = day;
            continue;
        }
        let held = day - buy;
        let gross = price - minimum;
        let cost = fee;
        if (held > 5) {
            cost += 1;
        }
        if (held > 10) {
            cost += 2;
        }
        let profit = gross - cost;
        if (profit <= 0) {
            continue;
        }
        if (profit > best) {
            best = profit;
            duration = held;
            continue;
        }
        if (profit == best && held < duration) {
            duration = held;
        }
    }
    if (best == 0) {
        return 0;
    }
    let bonus = 0;
    if (duration == 1) {
        bonus = 2;
    } else {
        if (duration <= 3) {
            bonus = 1;
        }
    }
    return best + bonus;
}'),

('40000000-0000-4000-8000-000000000004', '00000000-0000-4000-8000-000000000004',
 'TypeScript Ticket Queue', 'SNIPPET', 'MEDIUM',
 'function main(): void {
    const arrivals = [6, 3, 14, 0, 7, 19, 8, 2, 0, 11, 5, 9];
    const size = arrivals.length;
    let capacity = 8;
    let waiting = 0;
    let served = 0;
    let received = 0;
    let peak = 0;
    let peakHour = 0;
    let busy = 0;
    let idle = 0;
    let overtime = 0;
    let streak = 0;
    let longest = 0;
    for (let hour = 0; hour < size; hour++) {
        let incoming = arrivals[hour];
        received += incoming;
        waiting += incoming;
        let available = capacity;
        if (hour == 5) {
            available = 4;
        }
        if (waiting >= available) {
            served += available;
            waiting -= available;
            busy += 1;
        } else {
            idle += available - waiting;
            served += waiting;
            waiting = 0;
        }
        if (waiting > peak) {
            peak = waiting;
            peakHour = hour + 1;
        }
        if (waiting > 0) {
            streak += 1;
            if (streak > longest) {
                longest = streak;
            }
        } else {
            streak = 0;
        }
    }
    let pending = waiting;
    while (pending > 0) {
        pending -= capacity;
        overtime += 1;
    }
    console.log("Received: " + received);
    console.log("Served: " + served);
    console.log("Pending: " + waiting);
    console.log("Busiest hour: " + peakHour);
    console.log("Peak queue: " + peak);
    console.log("Busy hours: " + busy);
    console.log("Idle slots: " + idle);
    console.log("Longest backlog: " + longest);
    console.log("Extra hours: " + overtime);
    if (overtime > 0) {
        console.log("Extend the shift");
    } else {
        console.log("All tickets resolved");
    }
}

main();'),

('50000000-0000-4000-8000-000000000004', '00000000-0000-4000-8000-000000000004',
 'TypeScript Trail Planner', 'SNIPPET', 'MEDIUM',
 'function main(): void {
    const heights = [120, 150, 172, 160, 143, 192, 228, 204, 170, 135, 119, 125];
    const size = heights.length;
    let highest = heights[0];
    let lowest = heights[0];
    let ascent = 0;
    let descent = 0;
    let climb = 0;
    let best = 0;
    let summit = 0;
    let steep = 0;
    let flat = 0;
    let uphill = 0;
    let downhill = 0;
    let effort = 0;
    for (let i = 1; i < size; i++) {
        let height = heights[i];
        let change = height - heights[i - 1];
        effort += 5;
        if (height > highest) {
            highest = height;
            summit = i;
        }
        if (height < lowest) {
            lowest = height;
        }
        if (change > 0) {
            ascent += change;
            uphill += 1;
            climb += change;
            effort += change;
            if (climb > best) {
                best = climb;
            }
        } else {
            climb = 0;
            if (change == 0) {
                flat += 1;
            } else {
                descent -= change;
                downhill += 1;
            }
        }
        if (change > 30 || change < -30) {
            steep += 1;
        }
    }
    let span = highest - lowest;
    let net = ascent - descent;
    console.log("Summit stop: " + summit);
    console.log("Highest: " + highest);
    console.log("Elevation range: " + span);
    console.log("Total ascent: " + ascent);
    console.log("Total descent: " + descent);
    console.log("Net change: " + net);
    console.log("Longest climb: " + best);
    console.log("Steep sections: " + steep);
    console.log("Uphill: " + uphill);
    console.log("Downhill: " + downhill);
    console.log("Level: " + flat);
    console.log("Effort: " + effort);
    if (effort > 200) {
        console.log("Pack extra water");
    } else {
        console.log("Standard route");
    }
}

main();'),

('60000000-0000-4000-8000-000000000004', '00000000-0000-4000-8000-000000000004',
 'TypeScript Parcel Packing', 'SNIPPET', 'MEDIUM',
 'function main(): void {
    const weights = [7, 4, 5, 10, 22, 0, 8, 3, 2, 14, 1, 6];
    const size = weights.length;
    let limit = 15;
    let boxes = 0;
    let packed = 0;
    let rejected = 0;
    let total = 0;
    let current = 0;
    let lightest = limit;
    let heaviest = 0;
    let full = 0;
    let waste = 0;
    for (let i = 0; i < size; i++) {
        let weight = weights[i];
        if (weight <= 0 || weight > limit) {
            rejected += 1;
            continue;
        }
        if (current + weight > limit) {
            waste += limit - current;
            boxes += 1;
            current = 0;
        }
        current += weight;
        total += weight;
        packed += 1;
        if (weight < lightest) {
            lightest = weight;
        }
        if (weight > heaviest) {
            heaviest = weight;
        }
        if (current == limit) {
            full += 1;
            boxes += 1;
            current = 0;
        }
    }
    if (current > 0) {
        waste += limit - current;
        boxes += 1;
    }
    if (packed == 0) {
        lightest = 0;
    }
    let capacity = boxes * limit;
    let unused = capacity - total;
    console.log("Packed: " + packed);
    console.log("Rejected: " + rejected);
    console.log("Boxes: " + boxes);
    console.log("Full boxes: " + full);
    console.log("Total weight: " + total);
    console.log("Lightest: " + lightest);
    console.log("Heaviest: " + heaviest);
    console.log("Empty space: " + waste);
    if (unused != waste) {
        console.log("Check packing totals");
    } else {
        console.log("Packing verified");
    }
    if (rejected > 0) {
        console.log("Review rejected parcels");
    } else {
        console.log("Ready to ship");
    }
}

main();'),

('70000000-0000-4000-8000-000000000004', '00000000-0000-4000-8000-000000000004',
 'TypeScript Battery Reserve', 'FUNCTION', 'HARD',
 'function batteryReserve(changes: number[]): number {
    const size = changes.length;
    if (size == 0) {
        return 0;
    }
    let capacity = 100;
    let charge = 50;
    let reserve = 15;
    let lost = 0;
    let shortage = 0;
    let lowHours = 0;
    let longest = 0;
    let streak = 0;
    let recoveries = 0;
    for (let i = 0; i < size; i++) {
        let delta = changes[i];
        if (delta > capacity || delta < -capacity) {
            return -1;
        }
        let previous = charge;
        charge += delta;
        if (charge > capacity) {
            lost += charge - capacity;
            charge = capacity;
        }
        if (charge < 0) {
            shortage -= charge;
            charge = 0;
        }
        if (charge < reserve) {
            lowHours += 1;
            streak += 1;
            if (streak > longest) {
                longest = streak;
            }
        } else {
            streak = 0;
            if (previous < reserve) {
                recoveries += 1;
            }
        }
    }
    let score = 100;
    if (shortage > 0) {
        score -= 25;
        if (shortage >= capacity) {
            score -= 15;
        }
    }
    if (lost > capacity) {
        score -= 5;
    }
    if (longest >= 3) {
        score -= 10;
    }
    if (charge < reserve) {
        score -= 10;
    }
    let penalty = lowHours * 3;
    if (penalty > 40) {
        penalty = 40;
    }
    score -= penalty;
    score += recoveries;
    if (score < 0) {
        return 0;
    }
    if (score > 100) {
        return 100;
    }
    return score;
}'),

('80000000-0000-4000-8000-000000000004', '00000000-0000-4000-8000-000000000004',
 'TypeScript Trading Window', 'FUNCTION', 'HARD',
 'function tradingWindow(prices: number[]): number {
    const size = prices.length;
    if (size < 2) {
        return 0;
    }
    if (prices[0] <= 0) {
        return -1;
    }
    let fee = 2;
    let minimum = prices[0];
    let buy = 0;
    let best = 0;
    let duration = 0;
    let previous = minimum;
    let losses = 0;
    for (let day = 1; day < size; day++) {
        let price = prices[day];
        if (price <= 0) {
            return -1;
        }
        if (price < previous) {
            losses += 1;
        } else {
            losses = 0;
        }
        previous = price;
        if (price <= minimum) {
            minimum = price;
            buy = day;
            continue;
        }
        if (losses >= 3) {
            minimum = price;
            buy = day;
            continue;
        }
        let held = day - buy;
        let gross = price - minimum;
        let cost = fee;
        if (held > 5) {
            cost += 1;
        }
        if (held > 10) {
            cost += 2;
        }
        let profit = gross - cost;
        if (profit <= 0) {
            continue;
        }
        if (profit > best) {
            best = profit;
            duration = held;
            continue;
        }
        if (profit == best && held < duration) {
            duration = held;
        }
    }
    if (best == 0) {
        return 0;
    }
    let bonus = 0;
    if (duration == 1) {
        bonus = 2;
    } else {
        if (duration <= 3) {
            bonus = 1;
        }
    }
    return best + bonus;
}'),

('40000000-0000-4000-8000-000000000005', '00000000-0000-4000-8000-000000000005',
 'C Ticket Queue', 'SNIPPET', 'MEDIUM',
 '#include <stdio.h>

int main(void) {
    int arrivals[] = {6, 3, 14, 0, 7, 19, 8, 2, 0, 11, 5, 9};
    int size = sizeof(arrivals) / sizeof(arrivals[0]);
    int capacity = 8;
    int waiting = 0;
    int served = 0;
    int received = 0;
    int peak = 0;
    int peakHour = 0;
    int busy = 0;
    int idle = 0;
    int overtime = 0;
    int streak = 0;
    int longest = 0;
    for (int hour = 0; hour < size; hour++) {
        int incoming = arrivals[hour];
        received += incoming;
        waiting += incoming;
        int available = capacity;
        if (hour == 5) {
            available = 4;
        }
        if (waiting >= available) {
            served += available;
            waiting -= available;
            busy += 1;
        } else {
            idle += available - waiting;
            served += waiting;
            waiting = 0;
        }
        if (waiting > peak) {
            peak = waiting;
            peakHour = hour + 1;
        }
        if (waiting > 0) {
            streak += 1;
            if (streak > longest) {
                longest = streak;
            }
        } else {
            streak = 0;
        }
    }
    int pending = waiting;
    while (pending > 0) {
        pending -= capacity;
        overtime += 1;
    }
    printf("Received: %d\n", received);
    printf("Served: %d\n", served);
    printf("Pending: %d\n", waiting);
    printf("Busiest hour: %d\n", peakHour);
    printf("Peak queue: %d\n", peak);
    printf("Busy hours: %d\n", busy);
    printf("Idle slots: %d\n", idle);
    printf("Longest backlog: %d\n", longest);
    printf("Extra hours: %d\n", overtime);
    if (overtime > 0) {
        printf("Extend the shift\n");
    } else {
        printf("All tickets resolved\n");
    }
    return 0;
}'),

('50000000-0000-4000-8000-000000000005', '00000000-0000-4000-8000-000000000005',
 'C Trail Planner', 'SNIPPET', 'MEDIUM',
 '#include <stdio.h>

int main(void) {
    int heights[] = {120, 150, 172, 160, 143, 192, 228, 204, 170, 135, 119, 125};
    int size = sizeof(heights) / sizeof(heights[0]);
    int highest = heights[0];
    int lowest = heights[0];
    int ascent = 0;
    int descent = 0;
    int climb = 0;
    int best = 0;
    int summit = 0;
    int steep = 0;
    int flat = 0;
    int uphill = 0;
    int downhill = 0;
    int effort = 0;
    for (int i = 1; i < size; i++) {
        int height = heights[i];
        int change = height - heights[i - 1];
        effort += 5;
        if (height > highest) {
            highest = height;
            summit = i;
        }
        if (height < lowest) {
            lowest = height;
        }
        if (change > 0) {
            ascent += change;
            uphill += 1;
            climb += change;
            effort += change;
            if (climb > best) {
                best = climb;
            }
        } else {
            climb = 0;
            if (change == 0) {
                flat += 1;
            } else {
                descent -= change;
                downhill += 1;
            }
        }
        if (change > 30 || change < -30) {
            steep += 1;
        }
    }
    int span = highest - lowest;
    int net = ascent - descent;
    printf("Summit stop: %d\n", summit);
    printf("Highest: %d\n", highest);
    printf("Elevation range: %d\n", span);
    printf("Total ascent: %d\n", ascent);
    printf("Total descent: %d\n", descent);
    printf("Net change: %d\n", net);
    printf("Longest climb: %d\n", best);
    printf("Steep sections: %d\n", steep);
    printf("Uphill: %d\n", uphill);
    printf("Downhill: %d\n", downhill);
    printf("Level: %d\n", flat);
    printf("Effort: %d\n", effort);
    if (effort > 200) {
        printf("Pack extra water\n");
    } else {
        printf("Standard route\n");
    }
    return 0;
}'),

('60000000-0000-4000-8000-000000000005', '00000000-0000-4000-8000-000000000005',
 'C Parcel Packing', 'SNIPPET', 'MEDIUM',
 '#include <stdio.h>

int main(void) {
    int weights[] = {7, 4, 5, 10, 22, 0, 8, 3, 2, 14, 1, 6};
    int size = sizeof(weights) / sizeof(weights[0]);
    int limit = 15;
    int boxes = 0;
    int packed = 0;
    int rejected = 0;
    int total = 0;
    int current = 0;
    int lightest = limit;
    int heaviest = 0;
    int full = 0;
    int waste = 0;
    for (int i = 0; i < size; i++) {
        int weight = weights[i];
        if (weight <= 0 || weight > limit) {
            rejected += 1;
            continue;
        }
        if (current + weight > limit) {
            waste += limit - current;
            boxes += 1;
            current = 0;
        }
        current += weight;
        total += weight;
        packed += 1;
        if (weight < lightest) {
            lightest = weight;
        }
        if (weight > heaviest) {
            heaviest = weight;
        }
        if (current == limit) {
            full += 1;
            boxes += 1;
            current = 0;
        }
    }
    if (current > 0) {
        waste += limit - current;
        boxes += 1;
    }
    if (packed == 0) {
        lightest = 0;
    }
    int capacity = boxes * limit;
    int unused = capacity - total;
    printf("Packed: %d\n", packed);
    printf("Rejected: %d\n", rejected);
    printf("Boxes: %d\n", boxes);
    printf("Full boxes: %d\n", full);
    printf("Total weight: %d\n", total);
    printf("Lightest: %d\n", lightest);
    printf("Heaviest: %d\n", heaviest);
    printf("Empty space: %d\n", waste);
    if (unused != waste) {
        printf("Check packing totals\n");
    } else {
        printf("Packing verified\n");
    }
    if (rejected > 0) {
        printf("Review rejected parcels\n");
    } else {
        printf("Ready to ship\n");
    }
    return 0;
}'),

('70000000-0000-4000-8000-000000000005', '00000000-0000-4000-8000-000000000005',
 'C Battery Reserve', 'FUNCTION', 'HARD',
 'int batteryReserve(const int changes[], int size) {
    if (size == 0) {
        return 0;
    }
    int capacity = 100;
    int charge = 50;
    int reserve = 15;
    int lost = 0;
    int shortage = 0;
    int lowHours = 0;
    int longest = 0;
    int streak = 0;
    int recoveries = 0;
    for (int i = 0; i < size; i++) {
        int delta = changes[i];
        if (delta > capacity || delta < -capacity) {
            return -1;
        }
        int previous = charge;
        charge += delta;
        if (charge > capacity) {
            lost += charge - capacity;
            charge = capacity;
        }
        if (charge < 0) {
            shortage -= charge;
            charge = 0;
        }
        if (charge < reserve) {
            lowHours += 1;
            streak += 1;
            if (streak > longest) {
                longest = streak;
            }
        } else {
            streak = 0;
            if (previous < reserve) {
                recoveries += 1;
            }
        }
    }
    int score = 100;
    if (shortage > 0) {
        score -= 25;
        if (shortage >= capacity) {
            score -= 15;
        }
    }
    if (lost > capacity) {
        score -= 5;
    }
    if (longest >= 3) {
        score -= 10;
    }
    if (charge < reserve) {
        score -= 10;
    }
    int penalty = lowHours * 3;
    if (penalty > 40) {
        penalty = 40;
    }
    score -= penalty;
    score += recoveries;
    if (score < 0) {
        return 0;
    }
    if (score > 100) {
        return 100;
    }
    return score;
}'),

('80000000-0000-4000-8000-000000000005', '00000000-0000-4000-8000-000000000005',
 'C Trading Window', 'FUNCTION', 'HARD',
 'int tradingWindow(const int prices[], int size) {
    if (size < 2) {
        return 0;
    }
    if (prices[0] <= 0) {
        return -1;
    }
    int fee = 2;
    int minimum = prices[0];
    int buy = 0;
    int best = 0;
    int duration = 0;
    int previous = minimum;
    int losses = 0;
    for (int day = 1; day < size; day++) {
        int price = prices[day];
        if (price <= 0) {
            return -1;
        }
        if (price < previous) {
            losses += 1;
        } else {
            losses = 0;
        }
        previous = price;
        if (price <= minimum) {
            minimum = price;
            buy = day;
            continue;
        }
        if (losses >= 3) {
            minimum = price;
            buy = day;
            continue;
        }
        int held = day - buy;
        int gross = price - minimum;
        int cost = fee;
        if (held > 5) {
            cost += 1;
        }
        if (held > 10) {
            cost += 2;
        }
        int profit = gross - cost;
        if (profit <= 0) {
            continue;
        }
        if (profit > best) {
            best = profit;
            duration = held;
            continue;
        }
        if (profit == best && held < duration) {
            duration = held;
        }
    }
    if (best == 0) {
        return 0;
    }
    int bonus = 0;
    if (duration == 1) {
        bonus = 2;
    } else {
        if (duration <= 3) {
            bonus = 1;
        }
    }
    return best + bonus;
}'),

('40000000-0000-4000-8000-000000000006', '00000000-0000-4000-8000-000000000006',
 'SQL Branch Revenue', 'SNIPPET', 'MEDIUM',
 'WITH sales (branch, day_no, revenue) AS (
    VALUES
        (''A'', 1, 4),
        (''B'', 1, 3),
        (''C'', 1, 2),
        (''A'', 2, 5),
        (''B'', 2, 4),
        (''C'', 2, 3),
        (''A'', 3, 2),
        (''B'', 3, 5),
        (''C'', 3, 1)
),
daily AS (
    SELECT
        branch,
        day_no,
        revenue,
        LAG(revenue) OVER (
            PARTITION BY branch
            ORDER BY day_no
        ) AS previous_value
    FROM sales
),
summary AS (
    SELECT
        branch,
        COUNT(*) AS observations,
        MIN(revenue) AS lowest,
        MAX(revenue) AS highest,
        SUM(revenue) AS score,
        SUM(
            CASE
                WHEN revenue > previous_value THEN 1
                ELSE 0
            END
        ) AS increases
    FROM daily
    GROUP BY branch
),
ranked AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            ORDER BY score DESC
        ) AS position_no
    FROM summary
)
SELECT
    branch,
    score,
    highest - lowest AS spread,
    increases,
    position_no
FROM ranked
ORDER BY position_no, branch;'),

('50000000-0000-4000-8000-000000000006', '00000000-0000-4000-8000-000000000006',
 'SQL Delivery Times', 'SNIPPET', 'MEDIUM',
 'WITH deliveries (zone_id, day_no, minutes) AS (
    VALUES
        (''A'', 1, 4),
        (''B'', 1, 3),
        (''C'', 1, 2),
        (''A'', 2, 5),
        (''B'', 2, 4),
        (''C'', 2, 3),
        (''A'', 3, 2),
        (''B'', 3, 5),
        (''C'', 3, 1)
),
daily AS (
    SELECT
        zone_id,
        day_no,
        minutes,
        LAG(minutes) OVER (
            PARTITION BY zone_id
            ORDER BY day_no
        ) AS previous_value
    FROM deliveries
),
summary AS (
    SELECT
        zone_id,
        COUNT(*) AS observations,
        MIN(minutes) AS lowest,
        MAX(minutes) AS highest,
        AVG(minutes) AS score,
        SUM(
            CASE
                WHEN minutes > previous_value THEN 1
                ELSE 0
            END
        ) AS increases
    FROM daily
    GROUP BY zone_id
),
ranked AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            ORDER BY score ASC
        ) AS position_no
    FROM summary
)
SELECT
    zone_id,
    score,
    highest - lowest AS spread,
    increases,
    position_no
FROM ranked
ORDER BY position_no, zone_id;'),

('60000000-0000-4000-8000-000000000006', '00000000-0000-4000-8000-000000000006',
 'SQL Server Load', 'SNIPPET', 'MEDIUM',
 'WITH samples (host_id, day_no, load_pct) AS (
    VALUES
        (''A'', 1, 4),
        (''B'', 1, 3),
        (''C'', 1, 2),
        (''A'', 2, 5),
        (''B'', 2, 4),
        (''C'', 2, 3),
        (''A'', 3, 2),
        (''B'', 3, 5),
        (''C'', 3, 1)
),
daily AS (
    SELECT
        host_id,
        day_no,
        load_pct,
        LAG(load_pct) OVER (
            PARTITION BY host_id
            ORDER BY day_no
        ) AS previous_value
    FROM samples
),
summary AS (
    SELECT
        host_id,
        COUNT(*) AS observations,
        MIN(load_pct) AS lowest,
        MAX(load_pct) AS highest,
        MAX(load_pct) AS score,
        SUM(
            CASE
                WHEN load_pct > previous_value THEN 1
                ELSE 0
            END
        ) AS increases
    FROM daily
    GROUP BY host_id
),
ranked AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            ORDER BY score DESC
        ) AS position_no
    FROM summary
)
SELECT
    host_id,
    score,
    highest - lowest AS spread,
    increases,
    position_no
FROM ranked
ORDER BY position_no, host_id;'),

('70000000-0000-4000-8000-000000000006', '00000000-0000-4000-8000-000000000006',
 'SQL Station Rainfall', 'FUNCTION', 'HARD',
 'CREATE OR REPLACE FUNCTION rank_readings(
    labels text[],
    days integer[],
    measurements integer[]
)
RETURNS TABLE (
    label text,
    metric numeric,
    spread integer,
    increases bigint,
    position_no bigint
)
LANGUAGE SQL
AS $report$
WITH readings (station, day_no, rainfall) AS (
    SELECT *
    FROM unnest(labels, days, measurements)
),
daily AS (
    SELECT
        station,
        day_no,
        rainfall,
        LAG(rainfall) OVER (
            PARTITION BY station
            ORDER BY day_no
        ) AS previous_value
    FROM readings
),
summary AS (
    SELECT
        station,
        COUNT(*) AS observations,
        MIN(rainfall) AS lowest,
        MAX(rainfall) AS highest,
        SUM(rainfall) AS score,
        SUM(
            CASE
                WHEN rainfall > previous_value THEN 1
                ELSE 0
            END
        ) AS increases
    FROM daily
    GROUP BY station
),
ranked AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            ORDER BY score DESC
        ) AS position_no
    FROM summary
)
SELECT
    station,
    score::numeric,
    highest - lowest AS spread,
    increases,
    position_no
FROM ranked
ORDER BY position_no, station;
$report$;'),

('80000000-0000-4000-8000-000000000006', '00000000-0000-4000-8000-000000000006',
 'SQL Product Ratings', 'FUNCTION', 'HARD',
 'CREATE OR REPLACE FUNCTION rank_reviews(
    labels text[],
    days integer[],
    measurements integer[]
)
RETURNS TABLE (
    label text,
    metric numeric,
    spread integer,
    increases bigint,
    position_no bigint
)
LANGUAGE SQL
AS $report$
WITH reviews (product, day_no, rating) AS (
    SELECT *
    FROM unnest(labels, days, measurements)
),
daily AS (
    SELECT
        product,
        day_no,
        rating,
        LAG(rating) OVER (
            PARTITION BY product
            ORDER BY day_no
        ) AS previous_value
    FROM reviews
),
summary AS (
    SELECT
        product,
        COUNT(*) AS observations,
        MIN(rating) AS lowest,
        MAX(rating) AS highest,
        AVG(rating) AS score,
        SUM(
            CASE
                WHEN rating > previous_value THEN 1
                ELSE 0
            END
        ) AS increases
    FROM daily
    GROUP BY product
),
ranked AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            ORDER BY score DESC
        ) AS position_no
    FROM summary
)
SELECT
    product,
    score::numeric,
    highest - lowest AS spread,
    increases,
    position_no
FROM ranked
ORDER BY position_no, product;
$report$;'),

('90000000-0000-4000-8000-000000000006', '00000000-0000-4000-8000-000000000006',
 'SQL Daily Expenses', 'FUNCTION', 'HARD',
 'CREATE OR REPLACE FUNCTION rank_expenses(
    labels text[],
    days integer[],
    measurements integer[]
)
RETURNS TABLE (
    label text,
    metric numeric,
    spread integer,
    increases bigint,
    position_no bigint
)
LANGUAGE SQL
AS $report$
WITH expenses (category, day_no, amount) AS (
    SELECT *
    FROM unnest(labels, days, measurements)
),
daily AS (
    SELECT
        category,
        day_no,
        amount,
        LAG(amount) OVER (
            PARTITION BY category
            ORDER BY day_no
        ) AS previous_value
    FROM expenses
),
summary AS (
    SELECT
        category,
        COUNT(*) AS observations,
        MIN(amount) AS lowest,
        MAX(amount) AS highest,
        MAX(amount) AS score,
        SUM(
            CASE
                WHEN amount > previous_value THEN 1
                ELSE 0
            END
        ) AS increases
    FROM daily
    GROUP BY category
),
ranked AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            ORDER BY score ASC
        ) AS position_no
    FROM summary
)
SELECT
    category,
    score::numeric,
    highest - lowest AS spread,
    increases,
    position_no
FROM ranked
ORDER BY position_no, category;
$report$;');
