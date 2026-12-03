/// Result of a service operation: either [Ok] with a value or [Err] with a
/// dialog title and message.
sealed class Result<T> {
  const Result();
}

class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

class Err<T> extends Result<T> {
  const Err(this.judul, this.pesan);
  final String judul;
  final String pesan;
}
