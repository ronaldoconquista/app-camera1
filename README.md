# Vigia — monitoramento de câmeras leve (Flutter)

Sem assinatura, sem pop-ups, sem anúncios. Tema azul petróleo + verde menta.

## Criar o projeto
```bash
flutter create --org com.exemplo --project-name vigia vigia_app
cd vigia_app
# copie para dentro dele: lib/ e pubspec.yaml deste pacote
flutter pub get
flutter run
```

### Permissões
**Android** (`android/app/src/main/AndroidManifest.xml`), dentro de `<manifest>`:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>
```
e em `<application>`: `android:usesCleartextTraffic="true"` (HLS em http local).
Em `android/app/build.gradle`: `minSdkVersion 24`.

**iOS** (`ios/Runner/Info.plist`):
```xml
<key>NSLocalNetworkUsageDescription</key><string>Encontrar câmeras na rede local</string>
<key>NSPhotoLibraryAddUsageDescription</key><string>Salvar fotos e clipes das câmeras</string>
<key>NSAppTransportSecurity</key><dict><key>NSAllowsLocalNetworking</key><true/></dict>
```

## Testar com um stream local (RTSP + HLS)
Servidor de teste (MediaMTX) e um vídeo em loop:
```bash
docker run --rm -it -p 8554:8554 -p 8888:8888 bluenviron/mediamtx
ffmpeg -re -stream_loop -1 -i teste.mp4 -c copy -f rtsp rtsp://localhost:8554/cam1
```
No app: "+" e preencha:
- RTSP: `rtsp://IP_DO_PC:8554/cam1`
- HLS:  `http://IP_DO_PC:8888/cam1/index.m3u8`
- Emulador Android: use `10.0.2.2` no lugar do IP do PC.
- Para testar principal x substream: publique `cam1` e `cam1_sub` (outra resolução) e use `.../cam1_sub` no campo substream.

## Câmera Imou/Dahua real
Ative RTSP/ONVIF no app original (uma vez) e use:
- Principal: `rtsp://IP:554/cam/realmonitor?channel=1&subtype=0`
- Substream: `rtsp://IP:554/cam/realmonitor?channel=1&subtype=1`
- Usuário `admin` e a senha/código de segurança da câmera. Preferir IP fixo (reserva no roteador).

## Arquitetura do player
```
Camera (modelo)  ->  CamStream (1 Player libmpv/FFmpeg + hwdec)
                        |- reconexão: erro/fim de stream/watchdog 8 s sem frames, backoff 1-2-4-8-15 s
                        |- low-latency, RTSP sobre TCP, cache off, áudio sob demanda
                        |- setQuality(sub: bool): troca principal/substream reabrindo o mesmo player
                        |- takePhoto(): screenshot -> galeria (gal)
                        |- toggleRecord(): stream-record (cópia sem re-encode) -> galeria
                        '- kbps: bitrate de vídeo reportado pelo mpv
StreamView (vídeo + overlay conectando/reconectando + KB/s)
```
Regras de RAM: previews e mosaico usam **só substream**, no máx. 4 players ao mesmo tempo,
players são criados ao entrar na tela e destruídos ao sair (sem IndexedStack),
e o player grande pausa o preview do card enquanto está aberto.

## Estrutura
```
lib/
  main.dart, shell.dart
  core/theme.dart                 cores, tema claro/escuro, AppCard
  data/camera.dart                modelo + URL com credenciais
  data/app_state.dart             estado + SecureStorage (Keystore/Keychain)
  data/events_repo.dart           eventos (exemplo; ligar a ONVIF/NVR)
  player/cam_stream.dart          núcleo do player
  player/stream_view.dart         widget de vídeo/status
  features/home | live | mosaic | events | settings | add_camera
```

## Limites desta versão (roadmap)
- Eventos são de exemplo: falta ler ONVIF PullPoint/webhook do NVR.
- Linha do tempo de gravação (SD/NVR) e clique no evento para abrir o trecho: não implementados.
- PIP nativo e descoberta ONVIF (WS-Discovery) não implementados; hoje há varredura da porta 554.
- WebRTC: via MediaMTX o HLS/RTSP já cobre; WebRTC (WHEP) pode entrar depois.
- Notificações push exigem um backend/NVR emitindo eventos.

## Gerar o APK sem instalar nada (GitHub Actions)
1. Crie uma conta em github.com e um repositório **privado** novo.
2. Envie o conteúdo desta pasta (lib/, pubspec.yaml, .github/, README.md) pelo botão "Add file > Upload files".
3. Aba **Actions** > "Build APK" > **Run workflow**. Leva uns 5-10 minutos.
4. Abra a execução concluída, baixe o artefato **vigia-apk** (zip), extraia e instale o `app-release.apk` no celular.
Se falhar, copie o log do passo que ficou vermelho e envie para ajuste.

## Adicionar câmera pelo QR code (como no Imou)
"+" > **Escanear QR code** (ou escolha o modelo: Cube, Outdoor P&T, Bullet, Turret&Dome) > confira número de série e
código de segurança > **Próximo**. O app procura câmeras na sua rede Wi-Fi (porta 554), testa o login
`admin` + código de segurança por RTSP e, se confere, salva a câmera com os streams principal e substream.

Limites importantes:
- O QR da etiqueta traz o número de série (em alguns modelos, também o código). O código de segurança pode precisar ser digitado.
- O celular precisa estar no **mesmo Wi-Fi** da câmera. Acesso pela internet/4G (nuvem Imou) **não** está implementado: exigiria
  uma conta de desenvolvedor Imou Open Platform (appId/appSecret) e a API de nuvem deles.
- O RTSP precisa estar habilitado na câmera. Se o app disser que o código não confere ou que nada respondeu, confira isso no app original.
- A câmera usa a permissão de **Câmera** do Android para ler o QR.
