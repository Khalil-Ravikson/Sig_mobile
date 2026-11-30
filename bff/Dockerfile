# BFF do SIGUEMA Mobile. Build em 2 etapas: compila para um binario unico e
# roda numa imagem minima (sem SDK, sem shell).
FROM dart:stable AS build
WORKDIR /app
COPY pubspec.* ./
RUN dart pub get
COPY . .
RUN dart compile exe bin/bff.dart -o /app/bff

FROM scratch
COPY --from=build /runtime/ /
COPY --from=build /app/bff /app/bff
EXPOSE 4020
ENTRYPOINT ["/app/bff"]
