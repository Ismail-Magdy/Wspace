sealed class ConnectivityState {
  const ConnectivityState();
}

class ConnectivityOnline extends ConnectivityState {
  const ConnectivityOnline();
}

class ConnectivityOffline extends ConnectivityState {
  const ConnectivityOffline();
}

/// Shown Briefly After The Connection Returns, Then Becomes Online.
class ConnectivityBackOnline extends ConnectivityState {
  const ConnectivityBackOnline();
}
