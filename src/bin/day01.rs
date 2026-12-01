use std::cmp::Reverse;
use std::collections::HashMap;

use adventofcode2026::run_day;

fn count_frequencies(input: &str) -> Vec<(u64, usize)> {
    let mut counts = HashMap::new();
    for line in input.split_whitespace() {
        let num = line.parse::<u64>().unwrap();
        *counts.entry(num).or_default() += 1;
    }
    counts.into_iter().collect()
}

fn part1(input: &str) -> Option<u64> {
    let mut frequencies = count_frequencies(input);
    frequencies.sort_unstable_by_key(|&(_, count)| Reverse(count));
    Some(frequencies.iter().take(3).map(|(k, _)| *k).product())
}

fn part2(input: &str) -> Option<u64> {
    let mut frequencies = count_frequencies(input);
    frequencies.sort_unstable_by_key(|&(_, count)| count);
    Some(frequencies.iter().take(3).map(|(k, _)| *k).product())
}

fn main() {
    run_day(1, part1, part2);
}

#[cfg(test)]
mod tests {
    use adventofcode2026::read_example;

    use super::*;

    #[test]
    fn test_part1() {
        assert_eq!(part1(&read_example(1)), Some(186276));
    }

    #[test]
    fn test_part2() {
        assert_eq!(part2(&read_example(1)), Some(193050));
    }
}
