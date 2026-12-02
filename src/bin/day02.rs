use adventofcode2026::run_day;

const WAYPOINTS: &str = "roygbv";
const CYCLE: usize = WAYPOINTS.len();

fn idx(c: char) -> usize {
    WAYPOINTS.find(c).unwrap()
}

fn step(cur: usize, next: usize) -> usize {
    (next + CYCLE - 1 - cur) % CYCLE + 1
}

fn part1(input: &str) -> Option<usize> {
    let mut distance = 0;
    let mut cur = 0;

    for ch in input.trim().chars() {
        let next = idx(ch);
        distance += step(cur, next);
        cur = next;
    }

    Some(distance)
}

fn part2(input: &str) -> Option<usize> {
    let trimmed = input.trim();
    let Some(last) = trimmed.chars().map(|ch| step(0, idx(ch))).min() else {
        return Some(0);
    };

    Some((trimmed.len() - 1) * CYCLE + last)
}

fn main() {
    run_day(2, part1, part2);
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_part1() {
        const TESTCASES: [(&str, Option<usize>); 4] = [
            ("obbvb", Some(16)),
            ("roygbv", Some(11)),
            ("vbgyor", Some(30)),
            ("vvvvvv", Some(35)),
        ];

        for (instruction, answer) in TESTCASES {
            assert_eq!(part1(instruction), answer);
        }
    }

    #[test]
    fn test_part2() {
        const TESTCASES: [(&str, Option<usize>); 6] = [
            ("rybryb", Some(32)),
            ("vrvbvg", Some(33)),
            ("groovyyoyo", Some(55)),
            ("roygbvroygbvroygbv", Some(103)),
            ("vvvvvv", Some(35)),
            ("vvbb", Some(22)),
        ];

        for (instruction, answer) in TESTCASES {
            assert_eq!(part2(instruction), answer);
        }
    }
}
