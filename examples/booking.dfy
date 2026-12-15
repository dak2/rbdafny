method Book(occupied: set<int>, room: int) returns (after: set<int>)
  requires room !in occupied
  ensures room in after
  ensures occupied <= after
  ensures |after| == |occupied| + 1
{
  after := occupied + {room};
}
