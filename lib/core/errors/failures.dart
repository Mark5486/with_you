import 'package:equatable/equatable.dart';

import 'failure_kind.dart';

class Failure extends Equatable {
  const Failure(this.kind);

  final FailureKind kind;

  @override
  List<Object?> get props => [kind];
}
