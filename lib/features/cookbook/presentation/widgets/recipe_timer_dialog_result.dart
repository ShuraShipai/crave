class RecipeTimerDialogResult {
  const RecipeTimerDialogResult.set(this.minutes) : remove = false;
  const RecipeTimerDialogResult.remove() : minutes = null, remove = true;

  final int? minutes;
  final bool remove;
}
