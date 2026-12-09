/// Maps server generated challenge action URLs to endpoints safe for Flutter.
///
/// The notification payload is shared with the website. The website accepts
/// challenges through a CSRF protected HTML view; mobile must use the DRF API.
String mobileChallengeActionPath(String url, String actionId) {
  var path = Uri.parse(url).path;
  if (actionId == 'accept') {
    path = path.replaceFirst('/story/challenges/', '/story/api/challenges/');
  } else if (actionId == 'decline') {
    path = path.replaceFirst('/challenge/duels/', '/challenge/m/duels/');
  }
  return path;
}
