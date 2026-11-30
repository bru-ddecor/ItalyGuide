# Italy Guide

Guia de turismo em Flutter conectado à API da disciplina. O catálogo pode ser
consultado como visitante. Com uma conta da API, é possível cadastrar lugares,
enviar fotos e sincronizar favoritos. O login Google usa o Firebase, com
favoritos salvos no aparelho por conta Google.

## Rodar no Android

Com Flutter compatível com Dart 3.11 ou superior e o SDK Android instalado:

```sh
flutter pub get
flutter run
```

Para gerar um APK de demonstração, use `flutter build apk --debug`. O arquivo
fica em `build/app/outputs/flutter-apk/app-debug.apk`.

## Configurar login Google

1. Crie um projeto no Firebase Console e ative o provedor **Google** em
   **Authentication → Método de login**.
2. Cadastre um app Android com o pacote `com.example.italyguide`.
3. Rode `./gradlew signingReport` na pasta `android` depois de gerar o projeto
   com Flutter. Cadastre o SHA-1 do certificado que assina o APK no Firebase.
4. Baixe novamente o `google-services.json` após cadastrar a impressão digital e
   salve em `android/app/google-services.json`. O Gradle aplica o plugin Google
   Services automaticamente quando encontra esse arquivo.
5. Recompile o app e teste **Entrar com Google** no Android.

A API da disciplina fornece um JWT no login por e-mail e senha. Como o Swagger
não oferece troca do token do Firebase por esse JWT, o cadastro de lugares e os
favoritos sincronizados exigem uma conta da API.

## Demonstração

1. Crie uma conta por e-mail e entre no app. O campo de foto do perfil aceita
   uma URL HTTPS. A foto de um lugar pode vir da câmera ou da galeria.
2. Em **Explorar Itália**, use **Cadastrar lugar**, escolha uma categoria,
   preencha as coordenadas pelo GPS ou manualmente e envie uma foto.
3. Abra o mapa, toque no botão de localização e selecione o marcador de um
   estabelecimento para ver a foto, compartilhar ou abrir **Como chegar**.
4. Volte à lista, favorite um lugar e filtre pelos favoritos. O botão de
   orientação do mapa mostra a inclinação medida pelo acelerômetro.
5. Reabra o app para verificar a sessão e toque em **Sair** para encerrá-la.

[Documentação da API](https://guia.liliaborges.com.br/api-docs/)
