use adventofcode2026::run_day;

fn part1(input: &str) -> Option<i64> {
    let _ = input;
    None
}

fn part2(input: &str) -> Option<i64> {
    let _ = input;
    None
}

fn main() {
    run_day(__DAY_NUM__, part1, part2);
}

#[cfg(test)]
mod tests {
    use super::*;
    use adventofcode2026::read_example;

    #[test]
    fn test_part1() {
        assert_eq!(part1(&read_example(__DAY_NUM__)), None);
    }

    #[test]
    fn test_part2() {
        assert_eq!(part2(&read_example(__DAY_NUM__)), None);
    }
}
