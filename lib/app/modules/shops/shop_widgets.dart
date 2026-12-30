import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../models/shop_link.dart';
import '../../../services/shops_service.dart';
import '../../../theme/app_theme.dart';

/// Asks for the code a shop gave the rider, and joins that shop.
Future<void> showJoinShop(BuildContext context) async {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final bool? joined = await showDialog<bool>(
    context: context,
    builder: (_) => JoinShopDialog(onJoin: ShopsService.to.joinWithCode),
  );
  if (joined == true) {
    messenger.showSnackBar(
        const SnackBar(content: Text('You joined the shop. Its orders appear in Deliveries.')));
  }
}

class JoinShopDialog extends StatefulWidget {
  /// Returns null on success, or a message for the rider.
  final Future<String?> Function(String code) onJoin;
  const JoinShopDialog({super.key, required this.onJoin});

  @override
  State<JoinShopDialog> createState() => _JoinShopDialogState();
}

class _JoinShopDialogState extends State<JoinShopDialog> {
  final TextEditingController _code = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    if (_code.text.trim().isEmpty) {
      setState(() => _error = 'Enter the code from the shop.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final String? error = await widget.onJoin(_code.text.trim());
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Join a shop'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('The shop sees your name and phone number, and you see its orders.'),
            const SizedBox(height: 16),
            TextField(
              controller: _code,
              autocorrect: false,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: [LengthLimitingTextInputFormatter(20)],
              onSubmitted: (_) => _busy ? null : _join(),
              decoration: InputDecoration(
                  labelText: 'Code from the shop', errorText: _error, errorMaxLines: 3),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: _busy ? null : () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(onPressed: _busy ? null : _join, child: Text(_busy ? 'Joining…' : 'Join')),
        ],
      );
}

/// Invitations sent to the rider's own email address. Empty when there are none.
class ShopInvitesList extends StatelessWidget {
  const ShopInvitesList({super.key});

  @override
  Widget build(BuildContext context) => Obx(() => Column(
        children: [
          for (final invite in ShopsService.to.invites)
            ShopInviteCard(
              key: ValueKey(invite.id),
              invite: invite,
              onAnswer: (accept) => ShopsService.to.answer(invite, accept: accept),
            ),
        ],
      ));
}

class ShopInviteCard extends StatefulWidget {
  final ShopInvite invite;

  /// Returns null on success, or a message for the rider.
  final Future<String?> Function(bool accept) onAnswer;
  const ShopInviteCard({super.key, required this.invite, required this.onAnswer});

  @override
  State<ShopInviteCard> createState() => _ShopInviteCardState();
}

class _ShopInviteCardState extends State<ShopInviteCard> {
  bool _busy = false;
  String? _error;

  Future<void> _answer(bool accept) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final String? error = await widget.onAnswer(accept);
    // On success the invitation leaves the list, and this card with it.
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${widget.invite.shopName} wants you to deliver its orders',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('If you accept, the shop sees your name and phone number.',
                  style: TextStyle(color: AppColors.textSecondaryOf(context), fontSize: 13)),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_error!, style: const TextStyle(color: AppColors.danger)),
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: AppColors.primaryOf(context)),
                    onPressed: _busy ? null : () => _answer(true),
                    child: const Text('Accept'),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                      onPressed: _busy ? null : () => _answer(false),
                      child: const Text('Decline')),
                ],
              ),
            ],
          ),
        ),
      );
}

/// Profile section: the shops this rider works for.
class MyShopsCard extends StatelessWidget {
  const MyShopsCard({super.key});

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('My shops', style: TextStyle(fontWeight: FontWeight.w700)),
              Obx(() {
                final List<RiderShop> shops = ShopsService.to.shops.toList();
                if (shops.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text('Does a shop want you as its rider? Ask it for a code.',
                        style:
                            TextStyle(color: AppColors.textSecondaryOf(context), fontSize: 13)),
                  );
                }
                return Column(
                  children: [
                    for (final shop in shops)
                      Row(
                        children: [
                          Icon(Icons.storefront_outlined, color: AppColors.primaryOf(context)),
                          const SizedBox(width: 10),
                          Expanded(child: Text(shop.shopName)),
                          TextButton(
                              onPressed: () => _confirmLeave(context, shop),
                              child: const Text('Leave')),
                        ],
                      ),
                  ],
                );
              }),
              const SizedBox(height: 10),
              OutlinedButton(
                  onPressed: () => showJoinShop(context), child: const Text('Enter a code')),
            ],
          ),
        ),
      );

  Future<void> _confirmLeave(BuildContext context, RiderShop shop) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool? sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Leave ${shop.shopName}?'),
        content: const Text(
            'You stop seeing its new orders. Finish any delivery you already have from it.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Stay')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Leave')),
        ],
      ),
    );
    if (sure != true || await ShopsService.to.leave(shop)) return;
    messenger.showSnackBar(
        const SnackBar(content: Text('Could not leave the shop. Please try again.')));
  }
}
