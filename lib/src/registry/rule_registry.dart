import '../rules/rule.dart';

/// Registry for custom validation rules.
///
/// Built-in rules do not need to be registered. Registration is useful when
/// you want to expose custom rules by name (for example, for message lookup
/// or dynamic rule resolution).
class RuleRegistry {
  final Map<String, Rule> _rules = {};

  /// Registers a rule instance by its [Rule.name].
  ///
  /// If a rule with the same name already exists, it is replaced.
  void register(Rule rule) {
    _rules[rule.name] = rule;
  }

  /// Registers multiple rules.
  void registerAll(Iterable<Rule> rules) {
    for (final rule in rules) {
      register(rule);
    }
  }

  /// Returns the registered rule for [name], or `null`.
  Rule? resolve(String name) => _rules[name];

  /// Returns whether a rule named [name] is registered.
  bool contains(String name) => _rules.containsKey(name);

  /// Removes a rule by name.
  void unregister(String name) {
    _rules.remove(name);
  }

  /// Removes all registered rules.
  void clear() {
    _rules.clear();
  }

  /// A snapshot of registered rules keyed by name.
  Map<String, Rule> get rules => Map.unmodifiable(_rules);
}
