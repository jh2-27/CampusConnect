class FriendProfileDetails {
  const FriendProfileDetails({this.bio, this.socials = const {}});

  final String? bio;
  final Map<String, String> socials;
}
