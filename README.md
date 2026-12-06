# RAS Drive

POC SwiftUI + WidgetKit + Apple CarPlay pour superviser un gateway Parallels RAS.

## Sécurité locale

La configuration réelle est stockée dans `Config.local.json`, ignorée par Git et injectée uniquement dans les bundles locaux. Ne jamais committer ce fichier ni une clé API.

Copier `Config.local.json.example` vers `Config.local.json`, puis renseigner la configuration locale avant une compilation.

## Projet

- Application iPhone SwiftUI.
- Extension WidgetKit avec quatre widgets système.
- Interface CarPlay native avec navigation par pages et données du gateway.
- Endpoint par défaut du POC : `http://lab.rasinsider.com:18764`.

Ce dépôt est un POC RASInsider privé et ne constitue pas une application officielle Parallels.
