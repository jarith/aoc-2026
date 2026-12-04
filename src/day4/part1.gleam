import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string
import simplifile

const input_path = "src/day4/input.txt"

fn merge_chunk(
  pattern: List(String),
  chunk: List(String),
) -> Result(List(String), Nil) {
  case pattern, chunk {
    _, [] -> Ok(pattern)
    [pattern_head, ..pattern_tail], [chunk_head, ..chunk_tail]
      if pattern_head == "?" || chunk_head == "?" || pattern_head == chunk_head
    -> {
      let resolved = case pattern_head {
        "?" -> chunk_head
        _ -> pattern_head
      }

      use rest <- result.try(merge_chunk(pattern_tail, chunk_tail))
      Ok([resolved, ..rest])
    }

    _, _ -> Error(Nil)
  }
}

fn check_chunks(pattern: List(String), chunks: List(List(String))) -> Bool {
  case chunks {
    [] -> True
    [chunk, ..chunks_tail] ->
      case merge_chunk(pattern, chunk) {
        Ok(new_pattern) -> check_chunks(new_pattern, chunks_tail)
        Error(_) -> False
      }
  }
}

fn check_pattern(length: Int, barcode: List(String)) -> Bool {
  case list.sized_chunk(barcode, into: length) {
    [pattern, ..chunks] -> check_chunks(pattern, chunks)

    [] -> False
  }
}

fn get_barcode_print_const(barcode: String) -> Int {
  let barcode = barcode |> string.to_graphemes

  int.range(from: 1, to: list.length(barcode) + 1, with: [], run: list.prepend)
  |> list.reverse
  |> list.find(fn(pattern_length) { check_pattern(pattern_length, barcode) })
  |> result.unwrap(0)
}

fn solve(barcodes: List(String)) -> Int {
  barcodes
  |> list.fold(0, fn(acc, barcode) { acc + get_barcode_print_const(barcode) })
}

fn parse(content: String) -> List(String) {
  content
  |> string.trim
  |> string.split("\n")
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
