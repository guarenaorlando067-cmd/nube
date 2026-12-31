import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

const accent = Color(0xFF6C5CE7);
const bg = Color(0xFFF5F4F8);
const white = Color(0xFFFFFFFF);
const ink = Color(0xFF111114);
const grey = Color(0xFF75757D);
const red = Color(0xFFE5383B);

void main() => runApp(const CupertinoApp(
      title: 'Nube',
      debugShowCheckedModeBanner: false,
      theme: CupertinoThemeData(
          brightness: Brightness.light,
          primaryColor: accent,
          scaffoldBackgroundColor: white),
      home: Shell(),
    ));

/// Superficie de vidrio: desenfoque, brillo y borde claro.
class Glass extends StatelessWidget {
  const Glass({super.key, required this.child, this.radius = 30, this.padding});
  final Widget child;
  final double radius;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: r, boxShadow: const [
        BoxShadow(
            color: Color(0x1F000000), blurRadius: 18, blurStyle: BlurStyle.outer)
      ]),
      child: ClipRRect(
        borderRadius: r,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: r,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xCCFFFFFF), Color(0x80FFFFFF)],
              ),
              border: Border.all(color: const Color(0xE6FFFFFF)),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Botón que se encoge al tocarlo.
class Tap extends StatefulWidget {
  const Tap({super.key, required this.child, this.onTap, this.onLongPress});
  final Widget child;
  final VoidCallback? onTap, onLongPress;
  @override
  State<Tap> createState() => _TapState();
}

class _TapState extends State<Tap> {
  bool down = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => down = true),
        onTapUp: (_) => setState(() => down = false),
        onTapCancel: () => setState(() => down = false),
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        child: AnimatedScale(
          scale: down ? 0.95 : 1,
          duration: const Duration(milliseconds: 120),
          child: widget.child,
        ),
      );
}

Widget roundButton(IconData icon, VoidCallback onTap,
        {Color? fill, Color color = ink}) =>
    Tap(
      onTap: onTap,
      child: fill == null
          ? Glass(
              padding: const EdgeInsets.all(10),
              child: Icon(icon, size: 22, color: color))
          : Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
              child: Icon(icon, size: 22, color: white)),
    );

class Avatar extends StatelessWidget {
  const Avatar(this.name, {super.key, this.size = 52});
  final String name;
  final double size;
  @override
  Widget build(BuildContext context) {
    const colors = [
      Color(0xFF6C5CE7),
      Color(0xFF00A8A8),
      Color(0xFFE17055),
      Color(0xFF0984E3),
      Color(0xFFD63384),
    ];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors[name.codeUnitAt(0) % colors.length]),
      child: Text(name[0],
          style: TextStyle(
              color: white,
              fontSize: size * 0.4,
              fontWeight: FontWeight.w600)),
    );
  }
}

void soon(BuildContext context, String what) => showCupertinoDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (c) => CupertinoAlertDialog(
        title: Text(what),
        content: const Text('Próximamente'),
        actions: [
          CupertinoDialogAction(
              onPressed: () => Navigator.pop(c), child: const Text('Aceptar'))
        ],
      ),
    );

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 3;
  static const tabs = [
    (CupertinoIcons.circle, 'Novedades'),
    (CupertinoIcons.phone, 'Llamadas'),
    (CupertinoIcons.person_3, 'Comunidades'),
    (CupertinoIcons.chat_bubble_2, 'Chats'),
    (CupertinoIcons.person_crop_circle, 'Tú'),
  ];

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: tab == 4 ? bg : white,
      child: Stack(children: [
        SafeArea(
          bottom: false,
          child: switch (tab) {
            3 => const Chats(),
            4 => const Profile(),
            _ => Center(child: Text('${tabs[tab].$2}: próximamente')),
          },
        ),
        Positioned(
          left: 12,
          right: 12,
          bottom: MediaQuery.paddingOf(context).bottom + 10,
          child: Glass(
            radius: 36,
            padding: const EdgeInsets.all(4),
            child: LayoutBuilder(builder: (_, box) {
              final w = box.maxWidth / tabs.length;
              return SizedBox(
                height: 56,
                child: Stack(children: [
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.easeOutBack,
                    left: w * tab,
                    width: w,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0x1A6C5CE7),
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                  Row(children: [
                    for (var i = 0; i < tabs.length; i++)
                      Expanded(
                        child: Tap(
                          onTap: () => setState(() => tab = i),
                          child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(tabs[i].$1,
                                    size: 24, color: i == tab ? accent : ink),
                                const SizedBox(height: 2),
                                Text(tabs[i].$2,
                                    maxLines: 1,
                                    style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: i == tab ? accent : ink)),
                              ]),
                        ),
                      ),
                  ]),
                ]),
              );
            }),
          ),
        ),
      ]),
    );
  }
}

class ChatData {
  const ChatData(this.name, this.last, this.time,
      {this.unread = 0, this.group = false, this.fav = false});
  final String name, last, time;
  final int unread;
  final bool group, fav;
}

const allChats = [
  ChatData('Ana', '¿Nos vemos hoy?', '8:30', unread: 2, fav: true),
  ChatData('Familia', 'Mamá: feliz año a todos', '8:12',
      unread: 1, group: true),
  ChatData('Carlos', 'Listo, gracias', 'Ayer'),
  ChatData('Equipo Nube', 'Luis: ya salió la versión nueva', 'Ayer',
      group: true, fav: true),
  ChatData('Sofía', 'Foto', '29/12'),
  ChatData('Fútbol', 'Juan: ¿quién juega el sábado?', '28/12', group: true),
  ChatData('Andrés', 'Te llamo luego', '27/12'),
  ChatData('Valentina', 'Jajaja', '26/12'),
];

class Chats extends StatefulWidget {
  const Chats({super.key});
  @override
  State<Chats> createState() => _ChatsState();
}

class _ChatsState extends State<Chats> {
  int filter = 0;
  String query = '';
  static const filters = ['Todos', 'No leídos', 'Favoritos', 'Grupos'];

  @override
  Widget build(BuildContext context) {
    final list = allChats
        .where((c) =>
            c.name.toLowerCase().contains(query.toLowerCase()) &&
            switch (filter) {
              1 => c.unread > 0,
              2 => c.fav,
              3 => c.group,
              _ => true,
            })
        .toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 110),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            roundButton(
                CupertinoIcons.ellipsis, () => soon(context, 'Opciones')),
            const Spacer(),
            roundButton(
                CupertinoIcons.camera_fill, () => soon(context, 'Cámara')),
            const SizedBox(width: 10),
            roundButton(
                CupertinoIcons.plus, () => soon(context, 'Nuevo chat'),
                fill: accent),
          ]),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Text('Chats',
              style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: CupertinoSearchTextField(
            placeholder: 'Buscar',
            borderRadius: BorderRadius.circular(22),
            padding: const EdgeInsets.all(11),
            onChanged: (v) => setState(() => query = v),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Row(children: [
            for (var i = 0; i < filters.length; i++)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Tap(
                  onTap: () => setState(() => filter = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: filter == i ? const Color(0x266C5CE7) : white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0x1F000000)),
                    ),
                    child: Text(filters[i],
                        style: TextStyle(
                            fontSize: 14,
                            color: filter == i ? accent : grey)),
                  ),
                ),
              ),
          ]),
        ),
        for (final c in list)
          Tap(
            onTap: () => Navigator.push(context,
                CupertinoPageRoute<void>(builder: (_) => Chat(data: c))),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              child: Row(children: [
                Avatar(c.name),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 3),
                        Text(c.last,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: grey, fontSize: 15)),
                      ]),
                ),
                const SizedBox(width: 8),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(c.time,
                      style: TextStyle(
                          fontSize: 13, color: c.unread > 0 ? accent : grey)),
                  const SizedBox(height: 5),
                  if (c.unread > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(12)),
                      child: Text('${c.unread}',
                          style: const TextStyle(color: white, fontSize: 12)),
                    )
                  else
                    const SizedBox(height: 19),
                ]),
              ]),
            ),
          ),
      ],
    );
  }
}

Widget card(List<Widget> children) => Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      decoration: BoxDecoration(
          color: white, borderRadius: BorderRadius.circular(24)),
      child: Column(children: children),
    );

class Profile extends StatelessWidget {
  const Profile({super.key});

  Widget row(BuildContext context, IconData icon, String text,
          {VoidCallback? onTap}) =>
      Tap(
        onTap: onTap ?? () => soon(context, text),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Icon(icon, size: 22, color: ink),
            const SizedBox(width: 14),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 16))),
            const Icon(CupertinoIcons.chevron_right, size: 16, color: grey),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(0, 8, 0, 110),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              roundButton(
                  CupertinoIcons.search, () => soon(context, 'Buscar')),
              const Spacer(),
              roundButton(CupertinoIcons.qrcode, () => soon(context, 'Mi QR')),
              const SizedBox(width: 10),
              roundButton(
                  CupertinoIcons.pencil, () => soon(context, 'Editar perfil')),
            ]),
          ),
          const SizedBox(height: 12),
          const Center(child: Avatar('Yo', size: 110)),
          const SizedBox(height: 12),
          const Center(
              child: Text('Tu nombre',
                  style:
                      TextStyle(fontSize: 26, fontWeight: FontWeight.bold))),
          const Center(
              child: Text('@tu_usuario', style: TextStyle(color: grey))),
          const SizedBox(height: 20),
          card([
            row(context, CupertinoIcons.star, 'Destacados'),
            row(context, CupertinoIcons.calendar, 'Eventos'),
            row(context, CupertinoIcons.device_laptop,
                'Dispositivos vinculados'),
          ]),
          card([
            row(context, CupertinoIcons.lock, 'Privacidad',
                onTap: () => Navigator.push(context,
                    CupertinoPageRoute<void>(builder: (_) => const Privacy()))),
            row(context, CupertinoIcons.chat_bubble, 'Chats'),
            row(context, CupertinoIcons.paintbrush, 'Apariencia'),
            row(context, CupertinoIcons.bell, 'Notificaciones'),
            row(context, CupertinoIcons.arrow_up_arrow_down,
                'Almacenamiento y datos'),
          ]),
          card([
            row(context, CupertinoIcons.heart, 'Invitar amigos'),
            row(context, CupertinoIcons.question_circle, 'Ayuda'),
          ]),
        ],
      );
}

/// Ajustes activados (se reinician al cerrar la app).
final enabled = <String>{};

class Toggle extends StatefulWidget {
  const Toggle(this.title, {super.key, this.subtitle});
  final String title;
  final String? subtitle;
  @override
  State<Toggle> createState() => _ToggleState();
}

class _ToggleState extends State<Toggle> {
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.title, style: const TextStyle(fontSize: 16)),
                  if (widget.subtitle != null)
                    Text(widget.subtitle!,
                        style: const TextStyle(fontSize: 13, color: grey)),
                ]),
          ),
          const SizedBox(width: 8),
          CupertinoSwitch(
            value: enabled.contains(widget.title),
            activeTrackColor: accent,
            onChanged: (v) => setState(() => v
                ? enabled.add(widget.title)
                : enabled.remove(widget.title)),
          ),
        ]),
      );
}

class Privacy extends StatelessWidget {
  const Privacy({super.key});

  void contacts(BuildContext context) => showCupertinoDialog<void>(
        context: context,
        barrierDismissible: true,
        builder: (c) => Center(
          child: Container(
            margin: const EdgeInsets.all(28),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: white, borderRadius: BorderRadius.circular(32)),
            child: DefaultTextStyle(
              style: CupertinoTheme.of(c).textTheme.textStyle,
              child: SingleChildScrollView(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Text('Privacidad de contactos',
                      style: TextStyle(
                          fontSize: 19, fontWeight: FontWeight.bold)),
                  const Toggle('Ocultar confirmación de lectura'),
                  const Toggle('Ocultar audio escuchado'),
                  const Toggle('Ocultar escribiendo y grabando'),
                  const Toggle('Ocultar segundo check'),
                  CupertinoButton(
                      onPressed: () => Navigator.pop(c),
                      child: const Text('ACEPTAR')),
                ]),
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => CupertinoPageScaffold(
        backgroundColor: bg,
        navigationBar:
            const CupertinoNavigationBar(middle: Text('Privacidad')),
        child: SafeArea(
          child: ListView(padding: const EdgeInsets.only(top: 16), children: [
            card(const [
              Toggle('Ocultar en línea',
                  subtitle: 'Nadie puede verte en línea.'),
              Toggle('Ocultar etiqueta de reenviado'),
              Toggle('Ocultar vista de estados'),
              Toggle('Mensajes anti-eliminación',
                  subtitle: 'Los mensajes eliminados siguen visibles.'),
              Toggle('Estados anti-eliminación'),
            ]),
            card([
              Tap(
                onTap: () => contacts(context),
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(children: [
                    Icon(CupertinoIcons.person, color: ink),
                    SizedBox(width: 14),
                    Expanded(child: Text('Privacidad de contactos')),
                    Icon(CupertinoIcons.chevron_right, size: 16, color: grey),
                  ]),
                ),
              ),
            ]),
          ]),
        ),
      );
}

class Msg {
  Msg(this.text, this.mine, this.time);
  final String text, time;
  final bool mine;
  String? reaction;
}

/// Fondo cálido con un patrón de puntos.
class Wallpaper extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
        Offset.zero & size, Paint()..color = const Color(0xFFEFE7FA));
    final dot = Paint()..color = const Color(0x2E6C5CE7);
    for (var y = 0.0; y < size.height; y += 46) {
      for (var x = (y / 46).floor().isEven ? 0.0 : 23.0;
          x < size.width;
          x += 46) {
        canvas.drawCircle(Offset(x, y), 3.5, dot);
      }
    }
  }

  @override
  bool shouldRepaint(Wallpaper oldDelegate) => false;
}

/// Menú de vidrio con animación.
Future<void> glassMenu(BuildContext context, Alignment at, Widget child) =>
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Cerrar',
      barrierColor: const Color(0x33000000),
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (c, _, __) => SafeArea(
        child: Align(
          alignment: at,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: DefaultTextStyle(
                style: CupertinoTheme.of(c).textTheme.textStyle, child: child),
          ),
        ),
      ),
      transitionBuilder: (_, a, __, w) => FadeTransition(
        opacity: a,
        child: ScaleTransition(
          scale: Tween(begin: 0.85, end: 1.0)
              .animate(CurvedAnimation(parent: a, curve: Curves.easeOutBack)),
          alignment: at,
          child: w,
        ),
      ),
    );

Widget menuItem(IconData icon, String text, VoidCallback onTap,
        {Color color = ink}) =>
    Tap(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
        child: Row(children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 14),
          Expanded(
              child: Text(text, style: TextStyle(fontSize: 16, color: color))),
        ]),
      ),
    );

class Chat extends StatefulWidget {
  const Chat({super.key, required this.data});
  final ChatData data;
  @override
  State<Chat> createState() => _ChatState();
}

class _ChatState extends State<Chat> {
  final input = TextEditingController();
  late final messages = <Msg>[
    Msg('¡Hola! ¿Cómo va la app?', false, '8:25'),
    Msg('Ya compiló a la primera... casi', true, '8:27'),
    Msg('Mantén presionado un mensaje', false, '8:29'),
    Msg(widget.data.last, false, '8:30'),
  ];

  String now() {
    final t = TimeOfDay.now();
    return t;
  }

  void send() {
    final text = input.text.trim();
    if (text.isEmpty) return;
    setState(() => messages.add(Msg(text, true, now())));
    input.clear();
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void callMenu() {
    void pick(String s) {
      Navigator.pop(context);
      soon(context, s);
    }

    glassMenu(
      context,
      Alignment.topRight,
      SizedBox(
        width: 250,
        child: Glass(
          radius: 26,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            menuItem(
                CupertinoIcons.phone, 'Llamada', () => pick('Llamada')),
            menuItem(CupertinoIcons.videocam, 'Videollamada',
                () => pick('Videollamada')),
            menuItem(CupertinoIcons.link, 'Enviar enlace',
                () => pick('Enviar enlace')),
            menuItem(CupertinoIcons.calendar, 'Programar llamada',
                () => pick('Programar llamada')),
          ]),
        ),
      ),
    );
  }

  void messageMenu(Msg m) {
    HapticFeedback.mediumImpact();
    glassMenu(
      context,
      m.mine ? Alignment.centerRight : Alignment.centerLeft,
      SizedBox(
        width: 280,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Glass(
            padding: const EdgeInsets.all(8),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (final e in ['😂', '❤️', '🥹', '😮', '😢', '🙏'])
                    Tap(
                      onTap: () {
                        setState(() => m.reaction = e);
                        Navigator.pop(context);
                      },
                      child: Text(e, style: const TextStyle(fontSize: 27)),
                    ),
                ]),
          ),
          const SizedBox(height: 10),
          Glass(
            radius: 26,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              menuItem(CupertinoIcons.doc_on_doc, 'Copiar', () {
                Clipboard.setData(ClipboardData(text: m.text));
                Navigator.pop(context);
              }),
              menuItem(CupertinoIcons.arrowshape_turn_up_left, 'Responder',
                  () {
                input.text = '«${m.text}» ';
                Navigator.pop(context);
              }),
              menuItem(CupertinoIcons.delete, 'Eliminar', () {
                setState(() => messages.remove(m));
                Navigator.pop(context);
              }, color: red),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget bubble(Msg m) => Align(
        alignment: m.mine ? Alignment.centerRight : Alignment.centerLeft,
        child: Tap(
          onLongPress: () => messageMenu(m),
          child: Column(
              crossAxisAlignment: m.mine
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 6),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  constraints: const BoxConstraints(maxWidth: 290),
                  decoration: BoxDecoration(
                    color: m.mine ? const Color(0xFF2B2740) : white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Wrap(
                      alignment: WrapAlignment.end,
                      crossAxisAlignment: WrapCrossAlignment.end,
                      spacing: 8,
                      children: [
                        Text(m.text,
                            style: TextStyle(color: m.mine ? white : ink)),
                        Text(m.mine ? '${m.time} ✓✓' : m.time,
                            style: TextStyle(
                                fontSize: 11,
                                color:
                                    m.mine ? const Color(0xFFB9B2F5) : grey)),
                      ]),
                ),
                if (m.reaction != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                        color: white,
                        borderRadius: BorderRadius.circular(12)),
                    child: Text(m.reaction!),
                  ),
              ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return CupertinoPageScaffold(
      child: Stack(children: [
        Positioned.fill(child: CustomPaint(painter: Wallpaper())),
        Positioned.fill(
          child: ListView.builder(
            reverse: true,
            padding:
                EdgeInsets.fromLTRB(12, pad.top + 72, 12, pad.bottom + 78),
            itemCount: messages.length,
            itemBuilder: (_, i) => bubble(messages[messages.length - 1 - i]),
          ),
        ),
        Positioned(
          top: pad.top + 8,
          left: 10,
          right: 10,
          child: Row(children: [
            roundButton(
                CupertinoIcons.chevron_back, () => Navigator.pop(context)),
            const SizedBox(width: 8),
            Expanded(
              child: Glass(
                padding: const EdgeInsets.all(5),
                child: Row(children: [
                  Avatar(widget.data.name, size: 32),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(widget.data.name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ]),
              ),
            ),
            const SizedBox(width: 8),
            roundButton(CupertinoIcons.videocam, callMenu),
          ]),
        ),
        Positioned(
          left: 10,
          right: 10,
          bottom: pad.bottom + 8,
          child: Row(children: [
            roundButton(CupertinoIcons.plus, () => soon(context, 'Adjuntar')),
            const SizedBox(width: 8),
            Expanded(
              child: Glass(
                child: CupertinoTextField(
                  controller: input,
                  placeholder: 'Mensaje',
                  decoration: null,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  onSubmitted: (_) => send(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: input,
              builder: (_, v, __) => v.text.trim().isEmpty
                  ? roundButton(CupertinoIcons.mic_fill,
                      () => soon(context, 'Nota de voz'))
                  : roundButton(CupertinoIcons.arrow_up, send, fill: accent),
            ),
          ]),
        ),
      ]),
    );
  }
}
