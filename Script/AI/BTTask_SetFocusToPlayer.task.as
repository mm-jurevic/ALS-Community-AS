/** Set AIController's Focus to the Player's Pawn Actor. */
class UBTTask_SetFocusToPlayerAS : UBTTask_BlueprintBase {

    default NodeName = "Set Focus to Player AS";
#if EDITOR
    default CustomDescription = "Set Focus to player's pawn";
#endif

    UFUNCTION(BlueprintOverride)
    void ExecuteAI(AAIController OwnerController, APawn ControlledPawn) {
        APawn Pawn = Gameplay::GetPlayerPawn(0);
        if (Pawn.isValid()) {
            OwnerController.SetFocus(Pawn);
            FinishExecute(true);
            return;
        }

        FinishExecute(false);
    }
}
