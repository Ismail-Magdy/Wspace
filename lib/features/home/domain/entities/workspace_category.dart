/// Category Chips Map To The Room Types A Workspace Offers.
enum WorkspaceCategory {
  all(null),
  privateOffices("private"),
  sharedSpaces("shared"),
  meetingRooms("meeting");

  const WorkspaceCategory(this.roomType);

  /// Null Means Every Workspace Matches.
  final String? roomType;
}
