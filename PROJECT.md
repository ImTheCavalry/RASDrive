# RAS Drive iOS / CarPlay POC

Projet indépendant SwiftUI + WidgetKit. Aucun fichier de RASInsider, RetroGateway ou broker n'est modifié.

## État

- Endpoint par défaut : `http://lab.rasinsider.com:18764` (NAT vers `192.168.1.117:18764`).
- Le transport HTTP est volontairement conservé pour ce POC ; la clé Bearer doit donc être considérée comme exposée sur le trajet public.
- La configuration locale (`Config.local.json`) est ignorée par Git et injectée dans le bundle de l'app ; la clé n'est jamais affichée dans les logs.
- L'URL est modifiable depuis l'app iPhone, sans recompilation.
- Le widget est un POC WidgetKit avec timeline contrôlée par iOS ; il ne promet pas un rafraîchissement à 30 secondes.
- Les valeurs nulles restent nulles ; les dates ISO8601 à 7 décimales sont décodées par `JSONDecoder`.

## Compilation

```bash
xcodebuild -project RASDrive.xcodeproj -scheme RASDrive -sdk iphonesimulator -configuration Debug CODE_SIGNING_ALLOWED=NO build
```

Le runtime iOS doit être installé dans Xcode avant de lancer `simctl`. La validation CarPlay réelle exige un iPhone provisionné et, selon l'environnement, Device Hub/CarPlay Simulator ; elle n'est pas affirmée tant qu'elle n'a pas été observée.
