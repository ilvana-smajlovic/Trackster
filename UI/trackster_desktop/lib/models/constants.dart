// Values the API uses, as named constants

class Roles {
  static const admin = "Admin";
  static const regular = "Regular";
}

class MediaStates {
  // Being prepared by an admin; users don't see it yet
  static const draft = "draft";
  static const active = "active";
  static const hidden = "hidden";
}

class MediaActions {
  static const activate = "Activate";
  static const hide = "Hide";
  // Hidden -> Draft, to work on it again
  static const edit = "Edit";
}
