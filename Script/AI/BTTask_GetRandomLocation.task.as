/** Picks a random location reachable through NavMesh within the Max Distance from the Owning Pawn's current location and assigns it to the specified Blackboard Key. */
class UBTTask_GetRandomLocation : UBTTask_BlueprintBase {

    /** Maximum distance the random location picked may be from pawn. */
    UPROPERTY(Category = Navigation, EditAnywhere, meta = (ClampMin = 1))
    float MaxDistance = 1000.0;

    /** Navigation Query filter used when picking the location, only picks locations reachable using this filter when assigned. */
    UPROPERTY(Category = Navigation, EditAnywhere)
    TSubclassOf<UNavigationQueryFilter> Filter = nullptr;

    UPROPERTY(Category = Blackboard, EditAnywhere)
    FValueOrBBKey_Vector VectorBBKey;

    default NodeName = "Get Random Location";
#if EDITOR
    default CustomDescription = f"Get Random Location\nMax Distance: {}";
#endif

    UFUNCTION(BlueprintOverride)
    void ExecuteAI(AAIController OwnerController, APawn ControlledPawn) {
        FVector Destination;
        UNavigationSystemV1::GetRandomReachablePointInRadius(ControlledPawn.ActorLocation, Destination, MaxDistance, nullptr, Filter);

        BT::GetOwnersBlackboard(this).SetValueAsVector(VectorBBKey.Key, Destination);

        FinishExecute(true);
    }
}
