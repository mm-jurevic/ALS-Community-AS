UCLASS()
class AALSCharacterAS : AALSBaseCharacter {

    // -------------------- Properties --------------------

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "ALS|Component")
    USceneComponent HeldObjectRoot = nullptr;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "ALS|Component")
    USkeletalMeshComponent SkeletalMesh = nullptr;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "ALS|Component")
    UStaticMeshComponent StaticMesh = nullptr;

    // -------------------- Helpers --------------------

    // -------------------- Variables --------------------

    private bool bNeedsColorReset = false;

    // -------------------- Defaults --------------------

    // -------------------- Functions --------------------

    /** Implemented on BP to update held objects */
    UFUNCTION(BlueprintEvent, Category = "ALS|HeldObject")
    void UpdateHeldObject() {}

    UFUNCTION(BlueprintOverride)
    protected void Tick(float DeltaSeconds) {}

    UFUNCTION(BlueprintOverride)
    protected void BeginPlay() {}

    protected void OnOverlayStateChanged(EALSOverlayState PreviousState) {
        UpdateHeldObject();
    }

    UFUNCTION(BlueprintEvent, Category = "ALS|HeldObject")
    protected void UpdateHeldObjectAnimations() {}

    // -------------------- Proxy functions --------------------
}
