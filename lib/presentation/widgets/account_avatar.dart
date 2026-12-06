import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/infrastructure/db/database.dart';

/// アカウントのアイコン。URL が無い・読めないときは頭文字に落とす。
class AccountAvatar extends StatelessWidget {
  const AccountAvatar({super.key, required this.account, this.radius = 20});

  final AccountRow account;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final url = account.avatarUrl;
    final initial = account.username.isEmpty
        ? '?'
        : account.username.substring(0, 1).toUpperCase();
    final fallback = Text(initial);

    if (url == null || url.isEmpty) {
      return CircleAvatar(radius: radius, child: fallback);
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: ClipOval(
        child: Image.network(
          url,
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          // オフラインや 404 では黙って頭文字にする。
          errorBuilder: (_, _, _) => Center(child: fallback),
          loadingBuilder: (context, child, progress) =>
              progress == null ? child : const SizedBox.shrink(),
        ),
      ),
    );
  }
}
