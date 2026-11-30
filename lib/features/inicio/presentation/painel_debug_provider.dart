import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Liga o painel de dados reais no Início (alpha/debug com o BFF).
/// Desligado por padrão; só `backendOverrides()` o liga.
final painelDebugProvider = Provider<bool>((ref) => false);
