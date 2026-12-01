use std::cmp::Reverse;
use std::collections::HashMap;

use adventofcode2026::run_day;

fn part1(input: &str) -> Option<i64> {
    let mut results = input
        .trim()
        .split('\n')
        .map(|line| {
            line.parse::<i64>()
                .unwrap_or_else(|err| panic!("Failed to parse line '{line}': {err}"))
        })
        .fold(HashMap::<i64, usize>::new(), |mut acc, cur| {
            acc.entry(cur).and_modify(|count| *count += 1).or_insert(1);
            acc
        })
        .into_iter()
        .collect::<Vec<(_, _)>>();

    results.sort_by_key(|(_, v)| Reverse(*v));

    Some(results.iter().take(3).fold(1, |acc, (k, _)| acc * k))
}

fn part2(input: &str) -> Option<i64> {
    let mut results = input
        .trim()
        .split('\n')
        .map(|line| {
            line.parse::<i64>()
                .unwrap_or_else(|err| panic!("Failed to parse line '{line}': {err}"))
        })
        .fold(HashMap::<i64, usize>::new(), |mut acc, cur| {
            acc.entry(cur).and_modify(|count| *count += 1).or_insert(1);
            acc
        })
        .into_iter()
        .collect::<Vec<(_, _)>>();

    results.sort_by_key(|(_, v)| *v);

    Some(results.iter().take(3).fold(1, |acc, (k, _)| acc * k))
}

fn main() {
    run_day(1, part1, part2);
}

#[cfg(test)]
mod tests {
    use super::*;

    const EXAMPLE: &str = include_str!("../../inputs/day01.example.txt");

    #[test]
    fn test_part1() {
        assert_eq!(part1(EXAMPLE), Some(186276));
    }

    #[test]
    fn test_part2() {
        assert_eq!(part2(EXAMPLE), Some(193050));
    }
}
