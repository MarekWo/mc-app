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
  bool codeArrived(int gen) {
    if (gen != _gen || phase != SignOnPhase.signin) return false;
    _posted = true;
    return true;
  }

  /// No code for run [gen] (rate limit, network): the plain screen.
  bool codeFailed(int gen) {
    if (gen != _gen) return false;
    phase = SignOnPhase.ready;
    return true;
  }

  /// A main-frame page finished loading.
  SignOnStep pageFinished(String url) {
    switch (phase) {
      case SignOnPhase.logout:
        // Any older session of this view is gone (the page is the login).
        phase = SignOnPhase.signin;
        _posted = false;
        _tries++;
        return SignOnStep.signIn;
      case SignOnPhase.signin:
        // Only what the sign-in POST led to counts (the logout's login page
        // may finish twice).
        if (!_posted) return SignOnStep.none;
        _posted = false;
        if (Uri.tryParse(url)?.path == '/login' && next != '/login' && _tries < 2) {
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

  /// The page failed to load: stop covering it.
  void loadFailed() => phase = SignOnPhase.ready;

  /// Whether the run landed signed in (for the diagnostic log only).
  static bool signedIn(String url) => !isSignOnPage(url);
}
