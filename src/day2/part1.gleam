import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string
import simplifile

const input_path = "src/day2/input.txt"

fn solve(path: String) -> Int {
  let waypoints =
    string.repeat("roygbv", 1000)
    |> string.to_graphemes

  let #(_, ans) =
    path
    |> string.to_graphemes
    |> list.fold(#(waypoints, 0), fn(acc, step) {
      let new_waypoints = case list.first(acc.0) == Ok(step) {
        True -> acc.0 |> list.drop(6)
        False ->
          acc.0
          |> list.drop_while(fn(waypoint) { waypoint != step })
      }

      #(new_waypoints, acc.1 + list.length(acc.0) - list.length(new_waypoints))
    })

  ans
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
