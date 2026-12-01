use std::env;
use std::fmt::Display;
use std::fs;
use std::path::PathBuf;
use std::time::{Duration, Instant};

fn read_day_file(day: u8, example: bool) -> String {
    let filename = if example {
        format!("day{day:02}.example.txt")
    } else {
        format!("day{day:02}.txt")
    };

    let path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
        .join("inputs")
        .join(&filename);

    let raw = fs::read_to_string(&path).unwrap_or_else(|err| {
        if example {
            panic!(
                "Failed to read example input at {}: {err}\nPaste the example input into inputs/{filename}.",
                path.display()
            );
        } else {
            panic!(
                "Failed to read input at {}: {err}\nRun `aoc fetch {day}` to download it.",
                path.display()
            );
        }
    });

    raw.replace("\r\n", "\n")
}

pub fn read_input(day: u8) -> String {
    read_day_file(day, false)
}

pub fn read_example(day: u8) -> String {
    read_day_file(day, true)
}

pub fn run_day<T1, T2, F1, F2>(day: u8, part1: F1, part2: F2)
where
    T1: Display,
    T2: Display,
    F1: FnOnce(&str) -> Option<T1>,
    F2: FnOnce(&str) -> Option<T2>,
{
    let use_example = env::var("AOC_EXAMPLE")
        .map(|v| matches!(v.as_str(), "1" | "true" | "TRUE" | "yes"))
        .unwrap_or(false);

    let input = read_day_file(day, use_example);

    if use_example {
        println!("=== Day {day:02} (example) ===");
    } else {
        println!("=== Day {day:02} ===");
    }

    run_part("Part 1", || part1(&input));
    run_part("Part 2", || part2(&input));
}

fn run_part<T, F>(label: &str, solve: F)
where
    T: Display,
    F: FnOnce() -> Option<T>,
{
    let start = Instant::now();
    let result = solve();
    let elapsed = start.elapsed();

    match result {
        Some(answer) => println!("{label}: {answer} ({})", format_duration(elapsed)),
        None => println!("{label}: (unsolved)"),
    }
}

fn format_duration(d: Duration) -> String {
    let nanos = d.as_nanos();
    if nanos < 1_000 {
        format!("{nanos} ns")
    } else if nanos < 1_000_000 {
        format!("{:.2} µs", nanos as f64 / 1_000.0)
    } else if nanos < 1_000_000_000 {
        format!("{:.2} ms", nanos as f64 / 1_000_000.0)
    } else {
        format!("{:.3} s", d.as_secs_f64())
    }
}
