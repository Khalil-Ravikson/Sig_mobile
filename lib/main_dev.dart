import 'backend_indisponivel.dart';
import 'bootstrap.dart';
import 'core/config/app_config.dart';

/// Dev com o BFF: login real; o que o backend ainda não entrega mostra o erro
/// amigável (ver `backend_indisponivel.dart` e `docs/BFF.md`).
void main() => bootstrap(AppConfig.dev(), overrides: backendOverrides());
