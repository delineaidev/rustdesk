// DELine QuickSupport: contact details and a "submit a ticket" shortcut on the
// incoming-only home page. Everything comes from deline-support-* built-in
// options set at build time (see src/deline_qs.rs); without them nothing shows.
import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

const _kWecomQrAsset = 'assets/deline_wecom_qr.png';

String _option(String key) =>
    bind.mainGetBuildinOption(key: 'deline-support-$key').trim();

String _text(String key, String fallback) {
  final value = _option(key);
  return value.isEmpty ? fallback : value;
}

void _openTicketMail(String to) {
  final id = gFFI.serverModel.serverId.text.replaceAll(' ', '');
  final subject =
      '${_text('ticket-subject', '远程协助请求 / Remote support request')} - RustDesk ID $id';
  final body =
      'RustDesk ID: $id\n\n${_text('ticket-body', '请描述您遇到的问题 / Please describe the problem:')}\n';
  launchUrl(Uri.parse(
      'mailto:$to?subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}'));
}

class DelineContactPanel extends StatelessWidget {
  const DelineContactPanel({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final ticketEmail = _option('ticket-email');
    final email = _option('email');
    final phone = _option('phone');
    final showQr = _option('wecom-qr') == 'Y';
    if (ticketEmail.isEmpty && email.isEmpty && phone.isEmpty && !showQr) {
      return const SizedBox.shrink();
    }
    final title = _option('title');
    final style = Theme.of(context).textTheme.bodyMedium;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(),
        if (title.isNotEmpty)
          Text(title, style: Theme.of(context).textTheme.titleSmall)
              .marginOnly(bottom: 6),
        if (ticketEmail.isNotEmpty)
          ElevatedButton.icon(
            icon: const Icon(Icons.assignment_outlined, size: 18),
            label: Text(_text('ticket-text', '提交工单 / Submit a ticket')),
            onPressed: () => _openTicketMail(ticketEmail),
          ).marginOnly(bottom: 8),
        if (email.isNotEmpty)
          _ContactRow(
              icon: Icons.email_outlined,
              text: email,
              style: style,
              onTap: () => launchUrl(Uri(scheme: 'mailto', path: email))),
        if (phone.isNotEmpty)
          _ContactRow(
              icon: Icons.phone_outlined,
              text: phone,
              style: style,
              onTap: () => launchUrl(Uri(scheme: 'tel', path: phone))),
        if (showQr)
          Column(
            children: [
              Image.asset(_kWecomQrAsset,
                  width: 140,
                  height: 140,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink()),
              Text(_text('wecom-text', '企业微信扫码联系我们'), style: style),
            ],
          ).marginOnly(top: 8),
      ],
    ).marginSymmetric(horizontal: 20, vertical: 6);
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final TextStyle? style;
  final VoidCallback onTap;

  const _ContactRow(
      {required this.icon,
      required this.text,
      required this.style,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 16, color: style?.color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: style, overflow: TextOverflow.ellipsis),
          ),
        ],
      ).paddingSymmetric(vertical: 3),
    );
  }
}
