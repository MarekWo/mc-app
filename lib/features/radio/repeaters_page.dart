import 'dart:convert';

// Repeaters (baseline section 8, the 1.0 part): list, login, status,
// telemetry, clock, logout, the settings (WebView migration part 3,
// repeater_settings_page.dart), the neighbours (part 2,
// repeater_neighbours_page.dart), the command line (part 1,
// repeater_console_page.dart) and the regions (part 4,
// repeater_regions_page.dart). The path analyzer of its routes opens the
// server's web UI.
// About half of the replies of a repeater can be lost on air: each request
// is its own tap, shows its tries and keeps the last answer it got.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/login_drafts.dart';
import '../common/ui_helpers.dart';
import '../contacts/add_contact.dart' show disposeLater;
import '../webui/open_web_ui.dart';
import '../webui/web_links.dart';
import 'lpp_view.dart';
import 'op_runner.dart';
import 'probe_pages.dart';
import 'radio_page.dart' show durationShort;
import 'radio_providers.dart';
import 'repeater_console_page.dart';
import 'repeater_neighbours_page.dart';
import 'repeater_regions_page.dart';
import 'repeater_settings_page.dart';

class RepeatersPage extends ConsumerStatefulWidget {
  const RepeatersPage({super.key, required this.serverId});
  final String serverId;

  @override
  ConsumerState<RepeatersPage> createState() => _RepeatersPageState();
}

class _RepeatersPageState extends ConsumerState<RepeatersPage> {
  @override
  void initState() {
    super.initState();
    // Repeaters on the radio come from the contacts: load them once.
    Future(() async {
      final b = await ref.read(backendProvider(widget.serverId).future);
      try {
        await b.refreshContacts();
      } catch (_) {
        // offline: what is stored
      }
      if (mounted) ref.invalidate(repeatersProvider(widget.serverId));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final list = ref.watch(repeatersProvider(widget.serverId));
    final radio = isRadioNow(ref, widget.serverId);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.repeatersTitle)),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(repeatersProvider(widget.serverId)),
        child: list.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(children: [ListTile(title: Text(actionErrorText(l10n, e)))]),
          data: (rs) => rs.isEmpty
              ? ListView(children: [Padding(padding: const EdgeInsets.all(32), child: Text(radio ? l10n.repeatersNoneRadio : l10n.repeatersNone))])
              : ListView(children: [
                  for (final (i, r) in rs.indexed) ...[
                    if (i == 0 && r.listed) _header(context, radio ? l10n.repeatersListedRadio : l10n.repeatersListed),
                    if (!r.listed && (i == 0 || rs[i - 1].listed)) _header(context, l10n.repeatersOnRadio),
                    ListTile(
                      leading: Icon(Icons.cell_tower,
                          color: r.loggedIn && !r.stale ? Theme.of(context).colorScheme.primary : null),
                      title: Text(r.name.isEmpty ? r.publicKey.substring(0, 12) : r.name),
                      subtitle: Text(repeaterSessionText(l10n, r)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => RepeaterPage(serverId: widget.serverId, publicKey: r.publicKey, name: r.name),
                      )),
                    ),
                  ],
                ]),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, String t) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(t.toUpperCase(),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).colorScheme.primary)),
      );
}

/// The role in a sentence ("Logged in as ...").
String repeaterRoleText(AppLocalizations l10n, RepeaterRole role) => switch (role) {
      RepeaterRole.admin => l10n.roleAdmin,
      RepeaterRole.readWrite => l10n.roleReadWrite,
      RepeaterRole.readOnly => l10n.roleReadOnly,
      RepeaterRole.guest => l10n.repeaterRoleGuest,
    };

/// The role as a label (the session row).
String repeaterRoleShort(AppLocalizations l10n, RepeaterRole role) => switch (role) {
      RepeaterRole.admin => l10n.roleAdminShort,
      RepeaterRole.readWrite => l10n.roleReadWriteShort,
      RepeaterRole.readOnly => l10n.roleReadOnlyShort,
      RepeaterRole.guest => l10n.roleGuestShort,
    };

String repeaterSessionText(AppLocalizations l10n, RepeaterInfo r) {
  final parts = <String>[];
  final role = r.role;
  if (role != null) {
    parts.add(l10n.repeaterLoggedIn(repeaterRoleText(l10n, role)));
    if (r.stale) parts.add(l10n.roomStale);
  } else {
    parts.add(l10n.roomNotLoggedIn);
  }
  if (r.hasPassword) parts.add(l10n.repeaterPasswordSaved);
  return parts.join(' · ');
}

class RepeaterPage extends ConsumerStatefulWidget {
  const RepeaterPage({super.key, required this.serverId, required this.publicKey, required this.name});
  final String serverId;
  final String publicKey;
  final String name;

  @override
  ConsumerState<RepeaterPage> createState() => _RepeaterPageState();
}

class _RepeaterPageState extends ConsumerState<RepeaterPage> {
  bool _loggingIn = false;
  RepeaterLogin? _login;

  /// Logged out on this page (the server's list may not have the node).
  bool _loggedOut = false;
  Object? _loginError;
  int _loginFailures = 0;

  /// The advert being sent (one at a time).
  RepeaterAction? _advert;

  String get _id => widget.serverId;
  Future<MeshBackend> _backend() => ref.read(backendProvider(_id).future);

  RepeaterInfo? _info(List<RepeaterInfo>? list) {
    for (final r in list ?? const <RepeaterInfo>[]) {
      if (r.publicKey == widget.publicKey) return r;
    }
    return null;
  }

  Future<void> _doLogin(RepeaterInfo? r) async {
    final l10n = AppLocalizations.of(context);
    final input = await _askPassword(context, l10n, widget.name,
        hasSaved: r?.hasPassword ?? false,
        radio: ref.read(deviceProvider(_id)) != null,
        last: ref.read(loginDraftsProvider).of(_id, widget.publicKey));
    if (input != null && mounted) await _logInWith(input);
  }

  /// Also the last try once more, without the dialog.
  Future<void> _logInWith(LoginDraft input) async {
    if (_loggingIn) return;
    final drafts = ref.read(loginDraftsProvider)..keep(_id, widget.publicKey, input);
    setState(() {
      _loggingIn = true;
      _loginError = null;
    });
    // The login can take a minute: the page may be gone by then.
    final container = ProviderScope.containerOf(context);
    try {
      final b = await _backend();
      final res = await b.loginRepeater(widget.publicKey, input.useSaved ? null : input.password,
          save: input.save && !input.useSaved && input.password.isNotEmpty);
      drafts.worked(_id, widget.publicKey, input);
      if (!mounted) return;
      setState(() {
        _login = res;
        _loggedOut = false;
        _loginFailures = 0;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loginError = e;
        _loginFailures++;
      });
    } finally {
      if (mounted) setState(() => _loggingIn = false);
      container.invalidate(repeatersProvider(_id));
    }
  }

  Future<void> _logout() async {
    final l10n = AppLocalizations.of(context);
    if (!await confirm(context, l10n.logoutTitle(widget.name), l10n.repeaterLogoutBody, l10n.logout)) return;
    if (!mounted) return;
    final container = ProviderScope.containerOf(context);
    final b = await _backend();
    if (!mounted) return;
    final ok = await runAction(context, () => b.logoutRepeater(widget.publicKey), done: l10n.loggedOut);
    container.invalidate(repeatersProvider(_id));
    if (ok && mounted) {
      setState(() {
        _login = null;
        _loggedOut = true;
      });
    }
  }

  /// Sends a zero-hop or flood advert (admin), the outcome in a snack bar.
  Future<void> _sendAdvert(RepeaterAction a) async {
    final l10n = AppLocalizations.of(context);
    if (_advert != null) return;
    if (a == RepeaterAction.floodAdvert &&
        !await confirm(context, l10n.rsActFlood, l10n.rsActFloodBody, l10n.rsActSend)) {
      return;
    }
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _advert = a);
    String text;
    try {
      final o = await (await (await _backend()).repeaterAction(widget.publicKey, a)).result;
      text = o.applied
          ? (a == RepeaterAction.floodAdvert ? l10n.rpFloodAdvertSent : l10n.rpAdvertSent)
          : repeaterOutcomeText(l10n, o);
    } catch (e) {
      text = withMaybeDone(l10n, e, opErrorText(l10n, e));
    } finally {
      if (mounted) setState(() => _advert = null);
    }
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _webUi() async {
    final server = ref.read(configProvider).value?.server(_id);
    if (server == null) return;
    await openWebUi(context, ref, server, path: '/repeaters/manage?pubkey=${widget.publicKey}');
  }

  /// The Path Analyzer of the messages through it (web UI, signed in).
  Widget _analyzerTile(AppLocalizations l10n) {
    final name = widget.name.isEmpty ? l10n.typeRepeater : widget.name;
    return ListTile(
      key: const Key('repeater-analyzer'),
      leading: const Icon(Icons.analytics_outlined),
      title: Text(l10n.repeaterAnalyzer),
      subtitle: Text(l10n.repeaterAnalyzerHint),
      trailing: const Icon(Icons.open_in_new, size: 18),
      onTap: () => openWebLink(context, ref, _id, WebLink.analyzerRepeater(widget.publicKey),
          title: '$name: ${l10n.repeaterAnalyzer}'),
    );
  }

  /// What the session line does not say: the whole state, the reconnect,
  /// the saved password, the node's clock at the login.
  String _sessionInfo(AppLocalizations l10n, RepeaterInfo? r, bool known, RepeaterRole? role) {
    final login = _login;
    return [
      known
          ? repeaterSessionText(l10n, r!)
          : (role != null ? l10n.repeaterLoggedIn(repeaterRoleText(l10n, role)) : l10n.repeaterSessionUnknown),
      // What this login can do (firmware: only an admin gets the CLI).
      switch (role) {
        null => known ? l10n.repeaterNotLoggedInHelp : null,
        RepeaterRole.admin => null,
        RepeaterRole.guest => l10n.repeaterRoleGuestHelp,
        _ => l10n.repeaterRoleReadHelp,
      },
      if (r != null && r.stale) l10n.repeaterStaleHint,
      if (login != null && !_loggedOut) ...[
        if (login.nodeTime != null) _nodeClockText(l10n, login.nodeTime!),
        if (login.passwordSaved && !(r?.hasPassword ?? false)) l10n.repeaterPasswordSaved,
        if (login.warning == 'not_saved') l10n.repeaterNotSaved,
      ],
    ].nonNulls.join('\n\n');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final list = ref.watch(repeatersProvider(_id));
    final r = _info(list.value);
    final owner = ref.watch(roleProvider(_id)).value == DeviceRole.owner;
    final contact = ref.watch(contactProvider((_id, widget.publicKey))).value;
    // The server lists sessions of saved repeaters only; for the others
    // this page knows what it did itself.
    final known = r?.sessionKnown ?? false;
    final loggedIn = known ? r!.loggedIn : (_login != null && !_loggedOut);
    // null: not logged in, or not known.
    final RepeaterRole? role = known ? r!.role : (loggedIn ? _login!.sessionRole : null);
    // Nothing known of the session: every tool stays open (the node answers
    // when a session is there).
    final unknown = !known && !loggedIn;
    final adminOk = unknown || (role?.isAdmin ?? false);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final hybrid = ref.watch(webUiSupportProvider(_id)).value?.hybrid ?? false;
    // T18: the owner info with the version (any login); else anonymous.
    final caps = ref.watch(capabilitiesProvider(_id)).value ?? Capabilities.unknown;
    final ownerInfoOp = caps.has(Cap.repeaterOwnerInfo);
    // T18: the clock is an anonymous request; this server asks it without a login.
    final clockAnon = caps.has(Cap.repeaterClockAnonymous);
    final radio = isRadioNow(ref, _id);
    final canAdmin = !caps.lacks(Cap.repeaterAdmin);
    // T19: below an admin, the names of the regions it floods for (anonymous).
    final regionsAnon = caps.has(Cap.repeaterRegionsAnonymous);
    // With a login: the request with the version; before one the anonymous
    // request (name and owner only).
    final withVersion = ownerInfoOp && (loggedIn || unknown);
    Widget header(String t) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
          child: Text(t.toUpperCase(), style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary)),
        );
    final login = _login;
    final bool? isAdmin = unknown ? null : adminOk;
    final sessionRole = role != null
        ? repeaterRoleShort(l10n, role)
        : (known ? l10n.roomNotLoggedIn : l10n.repeaterSessionUnknownShort);
    final loginHint = owner ? l10n.repeaterLoginFirst : l10n.ownerOnly;
    // A logged-in request that keeps getting no reply: the node may have
    // dropped the session (reboot, or a guest evicted for a new login).
    Widget? relogin(BuildContext context, Object e, int failures) => loggedIn && isNoReply(e) && failures > 1
        ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l10n.repeaterNoReplyRelogin, key: const Key('repeater-relogin-hint')),
            TextButton.icon(
              key: const Key('repeater-relogin'),
              icon: const Icon(Icons.login),
              label: Text(l10n.repeaterLoginAgain),
              onPressed: owner && !_loggingIn ? () => _doLogin(r) : null,
            ),
          ])
        : null;
    // An admin-only tool: open, or why not, the rest behind the (i).
    // [page] opens a page; else [action] runs here.
    Widget adminTile(
        {required Key key,
        required IconData icon,
        required String title,
        required String hint,
        WidgetBuilder? page,
        RepeaterAction? action}) {
      final running = action != null && _advert == action;
      final can = owner && adminOk && (action == null || _advert == null);
      return ListTile(
        key: key,
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(!owner ? l10n.ownerOnly : (owner && adminOk ? hint : l10n.errAdminRequired)),
        trailing: running
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
            : (owner && adminOk) || !owner
                ? (action == null ? const Icon(Icons.chevron_right) : null)
                : InfoHint(l10n.repeaterAdminToolHint, key: Key('${(key as ValueKey<String>).value}-info')),
        enabled: can,
        onTap: action != null
            ? () => _sendAdvert(action)
            : () => Navigator.of(context).push(MaterialPageRoute<void>(builder: page!)),
      );
    }
    const gap = SizedBox(height: 12);
    final lastTry = ref.watch(loginDraftsProvider).of(_id, widget.publicKey);
    return Scaffold(
      appBar: AppBar(title: Text(widget.name.isEmpty ? l10n.typeRepeater : widget.name), actions: [
        IconButton(
          tooltip: l10n.refresh,
          icon: const Icon(Icons.refresh),
          onPressed: () => ref.invalidate(repeatersProvider(_id)),
        ),
      ]),
      body: ListView(children: [
        header(l10n.repeaterSession),
        ListTile(
          key: const Key('repeater-session'),
          title: Text(sessionRole),
          subtitle: r?.lastLoginAt == null
              ? null
              : Text(l10n.repeaterLastLogin(
                  DateFormat.yMd(locale).add_Hm().format(DateTime.fromMillisecondsSinceEpoch(r!.lastLoginAt! * 1000)))),
          trailing: InfoHint(
            _sessionInfo(l10n, r, known, role),
            key: const Key('repeater-session-info'),
            attention: (r != null && r.stale) || login?.warning == 'not_saved',
          ),
        ),
        if (_loginError != null && !_loggingIn)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              '${_loginError is ActionFailed && isNoReply(_loginError!) ? l10n.repeaterLoginTimeout : opErrorText(l10n, _loginError!)}'
              '${_loginFailures > 1 ? ' ${l10n.opFailedTimes(_loginFailures)}' : ''}',
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(spacing: 8, children: [
            if (_loginError != null && !_loggingIn && lastTry != null)
              FilledButton.icon(
                key: const Key('repeater-login-retry'),
                icon: const Icon(Icons.refresh),
                label: Text(l10n.opTryAgain),
                onPressed: owner && (contact == null || contact.onDevice) ? () => _logInWith(lastTry) : null,
              ),
            FilledButton.tonalIcon(
              icon: _loggingIn
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.login),
              label: Text(loggedIn ? l10n.repeaterLoginAgain : l10n.login),
              onPressed: owner && !_loggingIn && (contact == null || contact.onDevice) ? () => _doLogin(r) : null,
            ),
            if (loggedIn)
              OutlinedButton.icon(
                icon: const Icon(Icons.logout),
                label: Text(l10n.logout),
                onPressed: owner && !_loggingIn ? _logout : null,
              ),
          ]),
        ),
        if (contact != null && !contact.onDevice)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(l10n.repeaterNotOnRadio, style: TextStyle(color: theme.colorScheme.error)),
          ),
        // One tool each: no headers (Marek, 2026-12-15), the buttons say it.
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: OpRunner<RepeaterStatus>(
            actionLabel: l10n.repeaterRequestStatus,
            keepLabel: true,
            icon: Icons.monitor_heart_outlined,
            enabled: owner && (loggedIn || !known),
            disabledHint: loginHint,
            failureExtra: relogin,
            start: () async => (await _backend()).repeaterStatus(widget.publicKey),
            resultBuilder: (context, s) => RepeaterStatusView(status: s),
          ),
        ),
        gap,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: OpRunner<List<LppValue>>(
            actionLabel: l10n.telemetryRequest,
            keepLabel: true,
            icon: Icons.sensors,
            enabled: owner && (loggedIn || !known),
            disabledHint: loginHint,
            failureExtra: relogin,
            start: () async => (await _backend()).repeaterTelemetry(widget.publicKey),
            resultBuilder: (context, v) => LppView(values: v),
          ),
        ),
        gap,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: OpRunner<RepeaterOwnerInfo>(
            key: ValueKey('repeater-owner-$withVersion'),
            actionLabel: l10n.rpOwnerRequest,
            keepLabel: true,
            icon: Icons.badge_outlined,
            enabled: owner,
            disabledHint: loginHint,
            failureExtra: withVersion
                ? relogin
                : (context, e, failures) => isNoReply(e) ? Text(l10n.rpOwnerAnonNoReply) : null,
            start: () async => (await _backend()).repeaterOwnerInfo(widget.publicKey, withVersion: withVersion),
            resultBuilder: (context, o) => InfoSectionRows(rows: [
              (l10n.rpOwnerName, o.name ?? '—', null),
              (l10n.rpOwnerText, o.owner ?? l10n.rpOwnerNone, null),
              (
                l10n.rpOwnerFirmware,
                o.firmwareVersion ??
                    (o.versionTooOld
                        ? l10n.rpOwnerVersionTooOld
                        : (o.versionAsked
                            ? '—'
                            : (ownerInfoOp ? l10n.rpOwnerVersionLogin : l10n.rpOwnerVersionNeedsServer))),
                null
              ),
            ]),
          ),
        ),
        gap,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: OpRunner<RepeaterClock>(
            actionLabel: l10n.clockRead,
            keepLabel: true,
            icon: Icons.schedule,
            enabled: owner && (loggedIn || !known || clockAnon),
            disabledHint: loginHint,
            // Anonymous on air (direct route only, rate-limited): its
            // timeout says nothing of the session.
            failureExtra: (context, e, failures) =>
                radio && isNoReply(e) ? Text(l10n.rpOwnerAnonNoReply) : null,
            start: () async => (await _backend()).repeaterClock(widget.publicKey),
            resultBuilder: (context, c) {
              String t(int? ts) => ts == null
                  ? '—'
                  : DateFormat.yMd(locale).add_Hms().format(DateTime.fromMillisecondsSinceEpoch(ts * 1000));
              final off = c.offset;
              return InfoSectionRows(rows: [
                (l10n.repeaterClockNode, t(c.repeaterTime), null),
                (radio ? l10n.clockPhone : l10n.clockServer, t(c.serverTime), null),
                (
                  l10n.clockOffset,
                  off == null
                      ? '—'
                      : off.abs() <= 2
                          ? l10n.clockInSync
                          : off > 0
                              ? l10n.repeaterClockAheadBy(durationShort(off))
                              : l10n.repeaterClockBehindBy(durationShort(-off)),
                  off != null && off.abs() > 60 ? theme.colorScheme.error : null
                ),
              ]);
            },
          ),
        ),
        const SizedBox(height: 12),
        if (canAdmin)
          adminTile(
            key: const Key('repeater-settings'),
            icon: Icons.tune,
            title: l10n.rsTitle,
            hint: l10n.rsHint,
            page: (_) => RepeaterSettingsPage(
              serverId: _id,
              publicKey: widget.publicKey,
              name: contact?.name.isNotEmpty == true ? contact!.name : widget.name,
              isAdmin: isAdmin,
            ),
          ),
        // Every login gets the list; removing one needs an admin.
        if (!caps.lacks(Cap.repeaterNeighbours))
          ListTile(
            key: const Key('repeater-neighbours'),
            leading: const Icon(Icons.hub_outlined),
            title: Text(l10n.neighboursTitle),
            subtitle: Text(!owner ? l10n.ownerOnly : (loggedIn || unknown ? l10n.neighboursHint : l10n.repeaterLoginFirst)),
            trailing: const Icon(Icons.chevron_right),
            enabled: owner && (loggedIn || unknown),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => RepeaterNeighboursPage(
                serverId: _id,
                publicKey: widget.publicKey,
                name: widget.name,
                isAdmin: isAdmin,
              ),
            )),
          ),
        if (!caps.lacks(Cap.repeaterConsole))
          adminTile(
            key: const Key('repeater-console'),
            icon: Icons.terminal,
            title: l10n.consoleTitle,
            hint: l10n.consoleHint,
            page: (_) => RepeaterConsolePage(serverId: _id, publicKey: widget.publicKey, name: widget.name),
          ),
        // Below an admin (any login or none) the server may ask the
        // anonymous list of names; an admin gets the tree to edit.
        if (owner && !adminOk && regionsAnon)
          ListTile(
            key: const Key('repeater-regions'),
            leading: const Icon(Icons.signpost_outlined),
            title: Text(l10n.rgTitle),
            subtitle: Text(l10n.rgAnonHint),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => RepeaterRegionNamesPage(
                serverId: _id,
                publicKey: widget.publicKey,
                name: contact?.name.isNotEmpty == true ? contact!.name : widget.name,
              ),
            )),
          )
        else if (canAdmin)
          adminTile(
            key: const Key('repeater-regions'),
            icon: Icons.signpost_outlined,
            title: l10n.rgTitle,
            hint: l10n.rgHint,
            page: (_) => RepeaterRegionsPage(
              serverId: _id,
              publicKey: widget.publicKey,
              name: contact?.name.isNotEmpty == true ? contact!.name : widget.name,
              isAdmin: isAdmin,
            ),
          ),
        // T19: the web UI's adverts, admin only (the firmware runs no CLI
        // for another login).
        if (canAdmin)
          adminTile(
            key: const Key('repeater-advert'),
            icon: Icons.campaign_outlined,
            title: l10n.rpAdvert,
            hint: l10n.rpAdvertHint,
            action: RepeaterAction.zerohopAdvert,
          ),
        if (canAdmin)
          adminTile(
            key: const Key('repeater-flood-advert'),
            icon: Icons.podcasts,
            title: l10n.rpFloodAdvert,
            hint: l10n.rpFloodAdvertHint,
            action: RepeaterAction.floodAdvert,
          ),
        if (hybrid)
          _analyzerTile(l10n)
        else if (!radio)
          ListTile(
            key: const Key('repeater-web'),
            leading: const Icon(Icons.open_in_browser),
            title: Text(l10n.repeaterMoreInWeb),
            subtitle: Text(l10n.repeaterMoreInWebHint),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: _webUi,
          ),
        header(l10n.diagnostics),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(spacing: 8, runSpacing: 8, children: [
            if (contact != null)
              OutlinedButton.icon(
                icon: const Icon(Icons.network_ping),
                label: Text(l10n.pingStart),
                onPressed: owner ? () => showPingSheet(context, ref, _id, contact) : null,
              ),
            if (contact != null && traceHopsTo(contact) != null)
              OutlinedButton.icon(
                icon: const Icon(Icons.route),
                label: Text(l10n.traceTitle),
                onPressed: owner ? () => openTraceTo(context, _id, contact) : null,
              ),
          ]),
        ),
        const SizedBox(height: 32),
      ]),
    );
  }

  String _nodeClockText(AppLocalizations l10n, int nodeTime) {
    final behind = DateTime.now().millisecondsSinceEpoch ~/ 1000 - nodeTime;
    // A node that lost power may start at an old date and then sends rooms
    // and repeater posts no one sees as new.
    if (behind > 600) {
      return isRadioNow(ref, _id)
          ? l10n.repeaterClockBehindRadio(durationShort(behind))
          : l10n.repeaterClockBehind(durationShort(behind));
    }
    if (behind < -600) return l10n.repeaterClockAhead(durationShort(-behind));
    return l10n.repeaterClockOk;
  }
}

/// Password dialog, filled in as in the [last] try that failed. The
/// password goes to the server only, never stored on the phone. [radio]: a radio of
/// the phone's own, and the phone keeps it.
Future<LoginDraft?> _askPassword(BuildContext context, AppLocalizations l10n, String name,
    {required bool hasSaved, bool radio = false, LoginDraft? last}) async {
  final pass = TextEditingController(text: last?.password);
  var save = last?.save ?? false;
  var useSaved = hasSaved && (last?.useSaved ?? true);
  var hide = true;
  final go = await showDialog<bool>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, set) {
        final err = useSaved ? null : repeaterPasswordError(pass.text);
        return AlertDialog(
        title: Text(l10n.loginTitle(name)),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (hasSaved)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(radio ? l10n.useSavedPasswordRadio : l10n.useSavedPassword),
                value: useSaved,
                onChanged: (v) => set(() => useSaved = v ?? false),
              ),
            if (!useSaved) ...[
              TextField(
                controller: pass,
                obscureText: hide,
                autofocus: true,
                autocorrect: false,
                enableSuggestions: false,
                onChanged: (_) => set(() {}),
                decoration: InputDecoration(
                  counterText: '${utf8.encode(pass.text).length} / 15',
                  errorText: switch (err) {
                    'long' => l10n.repeaterPasswordTooLong,
                    'blank' => l10n.repeaterPasswordBlanks,
                    _ => null,
                  },
                  labelText: l10n.repeaterPassword,
                  helperText: radio ? l10n.repeaterPasswordHintRadio : l10n.repeaterPasswordHint,
                  helperMaxLines: 3,
                  suffixIcon: IconButton(
                    icon: Icon(hide ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => set(() => hide = !hide),
                  ),
                ),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(radio ? l10n.savePasswordOnPhone : l10n.savePasswordOnServer),
                value: save && pass.text.isNotEmpty,
                // The server keeps no empty password.
                onChanged: pass.text.isEmpty ? null : (v) => set(() => save = v ?? false),
              ),
            ],
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: err == 'long' || err == 'blank' ? null : () => Navigator.pop(c, true),
            child: Text(l10n.login),
          ),
        ],
      );
      },
    ),
  );
  final draft = LoginDraft(password: pass.text, save: save, useSaved: useSaved);
  disposeLater(pass);
  return go == true ? draft : null;
}

/// What the server refuses in a repeater password (check_password): more
/// than 15 UTF-8 bytes (the firmware keeps no more), blanks around it.
String? repeaterPasswordError(String p) {
  if (utf8.encode(p).length > 15) return 'long';
  if (p != p.trim()) return 'blank';
  return null;
}

class RepeaterStatusView extends StatelessWidget {
  const RepeaterStatusView({super.key, required this.status});
  final RepeaterStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = status;
    final up = s['uptime_secs'], tx = s['tx_air_secs'], rx = s['rx_air_secs'];
    final util = up != null && up > 0 && tx != null && rx != null ? (tx + rx) / up * 100 : null;
    String split(num? flood, num? direct) => '(flood ${numText(flood)} · direct ${numText(direct)})';
    return Column(children: [
      InfoSection(title: l10n.statusSystem, rows: [
        (l10n.statsBattery, voltsText(s['battery_mv'])),
        (l10n.statsUptime, durationText(up)),
        (l10n.statsQueue, numText(s['tx_queue_len'])),
        (l10n.statsErrors, numText(s['error_flags'])),
      ]),
      InfoSection(title: l10n.statusRadio, rows: [
        (l10n.statsRssi, numText(s['last_rssi'], unit: 'dBm')),
        (l10n.statsSnr, numText(s['last_snr'], unit: 'dB', decimals: 2)),
        (l10n.statsNoise, numText(s['noise_floor'], unit: 'dBm')),
        (l10n.statsTxAir, durationText(tx)),
        if (rx != null) (l10n.statsRxAir, durationText(rx)),
        if (util != null) (l10n.statsUtilisation, '${util.toStringAsFixed(2)} %'),
      ]),
      InfoSection(title: l10n.statusPackets, rows: [
        (l10n.statsSent, '${numText(s['packets_sent'])} ${split(s['sent_flood'], s['sent_direct'])}'),
        (l10n.statsReceived, '${numText(s['packets_recv'])} ${split(s['recv_flood'], s['recv_direct'])}'),
        (l10n.statsDuplicates, split(s['flood_dups'], s['direct_dups'])),
        if (s['recv_errors'] != null) (l10n.statsRxErrors, numText(s['recv_errors'])),
        if (s['posts'] != null) (l10n.statsPosts, '${numText(s['posts'])} / ${numText(s['post_pushes'])}'),
      ]),
    ]);
  }
}
