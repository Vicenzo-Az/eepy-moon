# Release do Eepy Moon (Android / Google Play)

Guia do zero até a loja. Fatos da Play Console mudam: confirme cada item na própria Console.

## 0. Antes de tudo: decisões permanentes

| Item | Onde | Observação |
|---|---|---|
| `applicationId` | `android/app/build.gradle(.kts)` | **Não muda nunca depois de publicar.** Ex.: `br.dev.vicenzo.eepymoon` |
| Nome exibido | `android:label` no `AndroidManifest.xml` | "Eepy Moon" |
| Versão | `pubspec.yaml` → `version: 1.0.0+1` | `1.0.0` é o nome visível; `+1` é o `versionCode`. **Todo upload exige `+N` maior que o anterior.** |
| E-mail da política | `docs/politica-de-privacidade.md` | Troque `SEU-EMAIL@EXEMPLO.COM` antes de publicar |

## 1. Política de privacidade no GitHub Pages

1. Troque o e-mail em `docs/politica-de-privacidade.md` e faça commit/push em `main`.
2. No GitHub: repositório → **Settings → Pages**.
3. *Source*: **Deploy from a branch**; *Branch*: `main`; pasta: **/docs**. Salvar.
4. Em 1–2 minutos a página fica em  
   `https://<seu-usuario>.github.io/<repositório>/politica-de-privacidade`
5. Abra a URL no navegador (sem login) para conferir. Essa URL vai na Play Console.

Obs.: Pages gratuito exige repositório **público**. O mesmo `.md` é usado dentro do app (Sobre → Privacidade), então há uma única fonte. Se alterar a política, publique uma nova versão do app também.

## 2. Chave de assinatura (upload key)

```powershell
keytool -genkey -v -keystore C:\Projetos\chaves\eepy-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

- Guarde o `.jks` **fora do repositório** e faça **backup em dois lugares**. Anote as senhas num gerenciador.
- Com o *Play App Signing* (padrão), a Google guarda a chave final; a sua é só de *upload* e pode ser redefinida com suporte se perdida. Mesmo assim, não perca.

Crie `android/key.properties` (**no .gitignore**):

```properties
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=C:/Projetos/chaves/eepy-upload.jks
```

Confirme que `android/.gitignore` contém `key.properties`, `*.jks`, `*.keystore`.

### Gradle (Kotlin DSL, `android/app/build.gradle.kts`)

No topo do arquivo:

```kotlin
import java.util.Properties
import java.io.FileInputStream

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}
```

Dentro de `android { ... }`:

```kotlin
signingConfigs {
    create("release") {
        keyAlias = keystoreProperties["keyAlias"] as String
        keyPassword = keystoreProperties["keyPassword"] as String
        storeFile = file(keystoreProperties["storeFile"] as String)
        storePassword = keystoreProperties["storePassword"] as String
    }
}
buildTypes {
    release {
        signingConfig = signingConfigs.getByName("release")
    }
}
```

Se o seu arquivo for `build.gradle` (Groovy), a sintaxe muda: me envie o arquivo e eu adapto.

## 3. Conferências no Android

- **targetSdk**: a Play exige API 36 (Android 16) ou superior para apps novos e atualizações. Use `flutter.targetSdkVersion` com Flutter recente, ou fixe o valor. Confirme o prazo vigente na Console.
- **Permissões**: o app só precisa de notificações (`POST_NOTIFICATIONS`) e reagendar lembretes após reinício (`RECEIVE_BOOT_COMPLETED`). **Não deve haver `INTERNET`** no manifesto *final* (a política diz que nada é enviado). Verifique após o build:  
  `android/app/build/intermediates/merged_manifests/release/.../AndroidManifest.xml`  
  Se aparecer `INTERNET`, descubra qual plugin a puxou antes de publicar.
- **Backup automático do Android (Auto Backup)**: por padrão o Flutter **não** desativa `allowBackup`, então ele já está ligado e já inclui o banco do app (limite de 25 MB, vai para o Drive do usuário, criptografado). Não é preciso criar regras. Opcional, para deixar explícito: `android:allowBackup="true"` na tag `<application>`. Teste:
  ```
  adb shell bmgr enable true
  adb shell bmgr backupnow br.dev.vicenzo.eepymoon
  ```
  Depois desinstale/reinstale e veja se os dados voltam. O backup manual em JSON continua necessário: Auto Backup só restaura em reinstalação/aparelho novo com a mesma conta Google e não é controlável pelo usuário.
- **Ícone/splash**: já feitos. Teste em aparelho real, release.

## 4. Gerar o pacote

```powershell
flutter clean
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter build appbundle --release
```

Saída: `build/app/outputs/bundle/release/app-release.aab`. Teste também um APK release no seu celular: `flutter build apk --release` e `flutter install`.

## 5. Conta e Play Console

1. Crie a conta de desenvolvedor (taxa única de ~US$ 25) e passe pela **verificação de identidade** (documento; pode levar dias).
2. **Atenção ao tipo de conta**: contas *pessoais* criadas após 13/11/2023 precisam de **teste fechado com pelo menos 12 testadores, ativos por 14 dias contínuos**, antes de pedir acesso à produção. Teste interno e aberto não contam. Contas de organização são isentas, mas exigem verificação da empresa (geralmente D-U-N-S). Comece a recrutar testadores cedo (amigos, colegas do IFSul); cada um precisa aceitar o convite e ficar inscrito.
3. **Criar app** → idioma padrão pt-BR, app (não jogo), gratuito.
4. **Painel → Configurar app**, preencher tudo:
   - **Política de privacidade**: a URL do passo 1.
   - **Acesso ao app**: sem login, tudo liberado.
   - **Anúncios**: não.
   - **Classificação de conteúdo**: questionário (sem conteúdo sensível).
   - **Público-alvo**: 18+ é o mais simples (app não é para crianças).
   - **Segurança dos dados**: coleta de dados **nenhuma**, compartilhamento **nenhum** (tudo fica no aparelho; o backup é um arquivo que o usuário compartilha por conta própria). Cuidado: o formulário deve bater com a política. Se for usar o Auto Backup, ele é recurso do sistema; confirme na Console como declarar.
   - **Apps de saúde**: declare que não é dispositivo médico/app de saúde regulado, se o formulário perguntar (a tela Sobre já traz esse aviso).
5. **Ficha da loja**: nome, descrição curta (80 caracteres), completa, ícone 512×512, imagem de destaque 1024×500, no mínimo 2 capturas de tela de celular.
6. **Play App Signing**: aceite ao criar a primeira versão e envie o `.aab` assinado com a upload key.

## 6. Trilhas, na ordem

1. **Teste interno** (até 100 testadores, sem revisão): valida upload, assinatura e instalação pela loja.
2. **Teste fechado**: os 12 testadores × 14 dias (contas pessoais). Colete feedback.
3. **Solicitar acesso à produção** (questionário na Console).
4. **Produção**: crie a versão, texto de novidades, envie para análise. A primeira análise pode levar dias.

Atualizações futuras: aumente o `+N` do `pubspec.yaml`, gere novo `.aab`, envie por uma trilha e promova.

## 7. Checklist final

- [ ] E-mail da política trocado; página abre sem login
- [ ] Nome do desenvolvedor na tela Sobre/política confere
- [ ] `applicationId` definitivo
- [ ] `key.properties` e `.jks` fora do git; backup do `.jks`
- [ ] targetSdk atende ao exigido
- [ ] Manifesto final sem `INTERNET`
- [ ] `flutter test` verde; APK release testado em aparelho real (lembretes, exportar, importar)
- [ ] Segurança dos dados na Console coerente com a política
- [ ] Capturas de tela, ícone 512, imagem 1024×500
- [ ] 12 testadores recrutados (conta pessoal)
