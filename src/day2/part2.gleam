import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/option
import gleam/result
import gleam/string
import simplifile

const input_path = "src/day2/input.txt"

fn get_frequencies(ids: List(String)) -> Dict(String, Int) {
  ids
  |> list.fold(dict.new(), fn(counts, id) {
    dict.upsert(counts, id, fn(count) { option.unwrap(count, 0) + 1 })
  })
}

fn dict_get(source: Dict(String, Int), key: String) -> Int {
  dict.get(source, key) |> result.unwrap(0)
}

fn solve(path: String) -> Int {
  let frequencies = get_frequencies(path |> string.to_graphemes)

  let r = dict_get(frequencies, "r") * 6
  let v = { dict_get(frequencies, "v") - 1 } * 6 + 5
  let b = { dict_get(frequencies, "b") - 1 } * 6 + 5
  let g = { dict_get(frequencies, "g") - 1 } * 6 + 5
  let y = { dict_get(frequencies, "y") - 1 } * 6 + 5
  let o = { dict_get(frequencies, "o") - 1 } * 6 + 5

  r + v + b + g + y + o
}

fn parse(content: String) -> String {
  content
  |> string.trim
}

fn run() -> Result(Int, String) {
  use file <- result.try(
    simplifile.read(from: input_path)
    |> result.map_error(fn(_) { "Failed to read the file" }),
  )

  Ok(file |> parse |> solve)
}

pub fn main() -> Nil {
  case run() {
    Ok(answer) -> answer |> int.to_string |> io.println
    Error(message) -> io.println_error(message)
  }
}
