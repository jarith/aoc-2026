import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/option
import gleam/result
import gleam/string
import simplifile

const input_path = "src/day1/input.txt"

fn frequencies(ids: List(Int)) -> Dict(Int, Int) {
  ids
  |> list.fold(dict.new(), fn(counts, id) {
    dict.upsert(counts, id, fn(count) { option.unwrap(count, 0) + 1 })
  })
}

fn solve(ids: List(Int)) -> Int {
  ids
  |> frequencies
  |> dict.to_list
  |> list.sort(by: fn(a, b) { int.compare(a.1, b.1) })
  |> list.take(3)
  |> list.map(fn(pair) { pair.0 })
  |> int.product
}

fn parse(content: String) -> Result(List(Int), Nil) {
  content
  |> string.trim
  |> string.split("\n")
  |> list.map(string.trim)
  |> list.try_map(int.parse)
}

fn run() -> Result(Int, String) {
  use content <- result.try(
    simplifile.read(from: input_path)
    |> result.map_error(fn(_) { "Failed to read the file" }),
  )

  use ids <- result.try(
    parse(content)
    |> result.map_error(fn(_) { "Failed to parse the file" }),
  )

  Ok(solve(ids))
}

pub fn main() -> Nil {
  case run() {
    Ok(answer) -> answer |> int.to_string |> io.println
    Error(message) -> io.println_error(message)
  }
}
