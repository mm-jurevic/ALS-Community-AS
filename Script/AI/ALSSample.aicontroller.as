class AALSSampleAIController : AAIController {

    // ---------------- Properties ------------------------

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "AI")
    UBehaviorTree Behavior;

    // ---------------- Functions ------------------------

    UFUNCTION(BlueprintOverride)
    void ReceivePossess(APawn PossessedPawn) {
        if (Behavior.isValid() && PossessedPawn.isValid()) {
            RunBehaviorTree(Behavior);
        }
    }
}
