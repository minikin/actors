/// Internal message type for method calls.
class MethodCall {
  final Symbol method;
  final List positionalArguments;
  final Map<Symbol, dynamic> namedArguments;

  MethodCall(this.method, this.positionalArguments, this.namedArguments);
}
