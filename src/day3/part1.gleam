import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string
import simplifile

const input_path = "src/day3/input.txt"

fn count_squares(forest: Dict(#(Int, Int), String), square_length: Int) -> Int {
  let shifts = [
    #(0, square_length + 1),
    #(square_length + 1, 0),
    #(square_length + 1, square_length + 1),
  ]

  dict.fold(forest, 0, fn(acc, position, value) {
    case value {
      "#" ->
        acc
        + {
          let trees =
            list.count(shifts, fn(shift) {
              dict.get(forest, #(position.0 + shift.0, position.1 + shift.1))
              == Ok("#")
            })

          case trees == 3 {
            True -> 1
            False -> 0
          }
        }
      _ -> acc
    }
  })
}

fn solve(grid: List(List(String))) -> Int {
  let forest =
    grid
    |> list.index_map(fn(row, i) {
      list.index_map(row, fn(value, j) { #(#(i, j), value) })
    })
    |> list.flatten
    |> dict.from_list

  int.range(from: list.length(grid), to: -1, with: [], run: list.prepend)
  |> list.fold(0, fn(acc, square_length) {
    acc + count_squares(forest, square_length)
  })
}

fn parse(content: String) -> List(List(String)) {
  content
  |> string.trim
  |> string.split("\n")
  |> list.map(string.to_graphemes)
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
