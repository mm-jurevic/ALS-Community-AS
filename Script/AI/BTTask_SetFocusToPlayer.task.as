/** Set AIController's Focus to the Player's Pawn Actor. */
class UBTTask_SetFocusToPlayer : UBTTask_BlueprintBase {

    default NodeName = "Set Focus to Player";
#if EDITOR
    default CustomDescription = "Set Focus to player's pawn";
#endif

    UFUNCTION(BlueprintOverride)
    void ExecuteAI(AAIController OwnerController, APawn ControlledPawn) {
        APawn Pawn = Gameplay::GetPlayerPawn(0);
        if (Pawn.isValid()) {
            OwnerController.SetFocus(Pawn);
            OwnerController.SetFocalPoint(Pawn.getPawnViewLocation());
            FinishExecute(true);
            return;
        }

        FinishExecute(false);
    }
}
