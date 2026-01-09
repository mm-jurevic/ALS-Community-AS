class ASampleAIController : AAIController {

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "AI")
    UBehaviorTree Behavior;

    UFUNCTION(BlueprintOverride)
    protected void ReceivePossess(APawn PossessedPawn) {
        if (Behavior.IsValid() && PossessedPawn.IsValid()) {
            RunBehaviorTree(Behavior);
        }
    }
}
