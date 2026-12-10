// The steps of the web view's sign-on (stage 4.10), apart from the WebView
// so they can be tested: POST /logout (an older session of the view, an
// owner's above all, would otherwise win over the device's role), then a
// fresh one-time code form-POSTed to the sign-in page, which redirects to
// the screen. Each run has a generation: answers of an older run (a code
// fetched before a refresh) are dropped.
import 'web_links.dart';

/// Where the sign-on is: the view stays covered until [ready].
enum SignOnPhase { logout, signin, ready }

/// What the page should do next.
enum SignOnStep {
  /// Nothing (an event of an older run or a repeated one).
  none,

  /// Load the screen without sign-on (older server).
  loadPlain,

  /// POST /logout.
  postLogout,

  /// Fetch a code and POST it ([SignOnFlow.codeArrived] / [SignOnFlow.posted]).
  signIn,

  /// The screen is there.
  done,
}

class SignOnFlow {
  SignOnFlow({required this.enabled, required this.next});

  /// The server signs the view on (API revision 8).
  final bool enabled;

  /// Where the sign-in leads.
  final String next;

  SignOnPhase phase = SignOnPhase.ready;
  int _gen = 0;
  int _tries = 0;
  bool _posted = false;

  /// The sign-in page's path of the posted code.
  String _signinPath = '/auth/app-signin';

  /// An event of the sign-in request itself was seen: what finishes after
  /// it is where the POST led. Android repeats events of the page before
  /// (the logout's login page) even after the POST went out.
  bool _viaSignin = false;

  /// The screen's path (where a good code leads).
  String get nextPath => Uri.tryParse(next)?.path ?? next;

  /// The current run; a code fetched for an older one is not posted.
  int get generation => _gen;

  bool get covered => phase != SignOnPhase.ready;

  /// First load, a refresh where the page never came, or a retry.
  SignOnStep start() {
    _gen++;
    _tries = 0;
    _posted = false;
    if (!enabled) {
      phase = SignOnPhase.ready;
      return SignOnStep.loadPlain;
    }
    phase = SignOnPhase.logout;
    return SignOnStep.postLogout;
  }

  /// The code for run [gen] is here: post it (true) or drop it (false).
  bool codeArrived(int gen, {String signinPath = '/auth/app-signin'}) {
    if (gen != _gen || phase != SignOnPhase.signin) return false;
    _posted = true;
    _viaSignin = false;
    _signinPath = signinPath;
    return true;
  }

  /// A main-frame page of the visible view started loading.
  void pageStarted(String url) {
    if (phase == SignOnPhase.signin && _posted && Uri.tryParse(url)?.path == _signinPath) _viaSignin = true;
  }

  /// No code for run [gen] (rate limit, network): the plain screen.
  bool codeFailed(int gen) {
    if (gen != _gen) return false;
    phase = SignOnPhase.ready;
    return true;
  }

  /// The logout's page (the login, or the demo's chat) finished loading
  /// for run [gen]: get a code and sign in.
  SignOnStep logoutFinished(int gen) {
    if (gen != _gen || phase != SignOnPhase.logout) return SignOnStep.none;
    phase = SignOnPhase.signin;
    _posted = false;
    _tries++;
    return SignOnStep.signIn;
  }

  /// A main-frame page of the visible view finished loading.
  SignOnStep pageFinished(String url) {
    switch (phase) {
      case SignOnPhase.logout:
        // The page calls [logoutFinished] for this one.
        return SignOnStep.none;
      case SignOnPhase.signin:
        // Only what the sign-in POST led to counts (the logout's login page
        // may finish again after the POST went out).
        if (!_posted) return SignOnStep.none;
        final u = Uri.tryParse(url);
        final path = u?.path ?? '';
        if (path == _signinPath) {
          // The sign-in request itself (reported before its redirect).
          _viaSignin = true;
          return SignOnStep.none;
        }
        // The login page with `next` is what a spent or expired code leads
        // to; the logout's own login page has none.
        final failed = path == '/login' && (u?.queryParameters.containsKey('next') ?? false);
        if (!_viaSignin && !failed && path != nextPath) return SignOnStep.none;
        _posted = false;
        if (path == '/login' && nextPath != '/login' && _tries < 2) {
          // The code was spent or ran out (a slow proxy login): once more.
          _tries++;
          return SignOnStep.signIn;
        }
        phase = SignOnPhase.ready;
        return SignOnStep.done;
      case SignOnPhase.ready:
        return SignOnStep.none;
    }
  }

  /// The page failed to load, or nothing came in time: stop covering it.
  void loadFailed() => phase = SignOnPhase.ready;

  /// Nothing came for run [gen] in time: uncover (true) unless it moved on.
  bool timedOut(int gen) {
    if (gen != _gen || !covered) return false;
    phase = SignOnPhase.ready;
    return true;
  }

  /// Whether the run landed signed in (for the diagnostic log only).
  static bool signedIn(String url) => !isSignOnPage(url);
}
