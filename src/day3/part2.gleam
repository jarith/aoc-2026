import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/set.{type Set}
import gleam/string
import simplifile

const input_path = "src/day3/input.txt"

fn count_squares(forest: Set(#(Int, Int))) -> Int {
  set.fold(forest, 0, fn(total, first) {
    let #(x1, y1) = first

    set.fold(forest, total, fn(count, second) {
      let #(x2, y2) = second
      let dx = x2 - x1
      let dy = y2 - y1

      let matches =
        dx > 0
        && dy >= 0
        && set.contains(forest, #(x1 - dy, y1 + dx))
        && set.contains(forest, #(x2 - dy, y2 + dx))

      case matches {
        True -> count + 1
        False -> count
      }
    })
  })
}

fn solve(grid: List(List(String))) -> Int {
  grid
  |> list.index_map(fn(row, i) {
    list.index_map(row, fn(value, j) { #(#(i, j), value) })
  })
  |> list.flatten
  |> list.filter_map(fn(cell) {
    case cell {
      #(position, "#") -> Ok(position)
      _ -> Error(Nil)
    }
  })
  |> set.from_list
  |> count_squares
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
