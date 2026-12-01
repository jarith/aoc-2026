import gleam/io
import simplifile

pub fn main() {
  case simplifile.read(from: "input.txt") {
    Ok(content) -> io.println(content)
    Error(_) -> io.println_error("Failed to read the file")
  }
}
