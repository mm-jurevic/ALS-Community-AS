UCLASS()
class AALSCharacterAS : AALSBaseCharacter {

    // -------------------- Properties --------------------

    UPROPERTY(DefaultComponent, Attach = CharacterMesh0, EditAnywhere, BlueprintReadWrite, Category = "ALS|Component")
    USceneComponent HeldObjectRoot;

    UPROPERTY(DefaultComponent, Attach = HeldObjectRoot, EditAnywhere, BlueprintReadWrite, Category = "ALS|Component")
    USkeletalMeshComponent SkeletalMesh;

    UPROPERTY(DefaultComponent, Attach = HeldObjectRoot, EditAnywhere, BlueprintReadWrite, Category = "ALS|Component")
    UStaticMeshComponent StaticMesh;

    UPROPERTY(DefaultComponent)
    UFootstepComponent FootstepComponent;

    // -------------------- Variables --------------------

    private bool bNeedsColorReset = false;

    // -------------------- Defaults --------------------

    default AIControllerClass = AALSAIController;

    // -------------------- Functions --------------------

    UFUNCTION(BlueprintEvent, Category = "ALS|HeldObject")
    void UpdateHeldObject() {
        /** Implemented on BP to update held objects */
    }

    // TODO: override of parent AS
    UFUNCTION(BlueprintCallable, Category = "ALS|HeldObject")
    void ClearHeldObject() {
        StaticMesh.SetStaticMesh(nullptr);
        SkeletalMesh.SetSkeletalMeshAsset(nullptr);
        SkeletalMesh.SetAnimInstanceClass(nullptr);
    }

    // TODO: override of parent AS
    UFUNCTION(BlueprintCallable, Category = "ALS|HeldObject")
    void AttachToHand(UStaticMesh newStaticMesh, USkeletalMesh newSkeletalMesh, UClass newAnimClass, bool bLeftHand, FVector offset) {
        ClearHeldObject();

        if (newStaticMesh.isValid()) {
            StaticMesh.SetStaticMesh(newStaticMesh);
        } else if (IsValid(newSkeletalMesh)) {
            SkeletalMesh.SetSkeletalMeshAsset(newSkeletalMesh);
            if (IsValid(newAnimClass)) {
                SkeletalMesh.SetAnimInstanceClass(newAnimClass);
            }
        }

        FName attachBone;
        if (bLeftHand) {
            attachBone = n"VB LHS_ik_hand_gun";
        } else {
            attachBone = n"VB RHS_ik_hand_gun";
        }

        HeldObjectRoot.AttachToComponent(Mesh, attachBone, EAttachmentRule::SnapToTarget);
        HeldObjectRoot.SetRelativeLocation(offset);
    }

    // TODO: override of parent AS
    UFUNCTION(BlueprintOverride)
    void RagdollStart() {
        ClearHeldObject();
        RagdollStart_Super();
    }

    // TODO: override of parent AS
    UFUNCTION(BlueprintOverride)
    void RagdollEnd() {
        RagdollEnd_Super();
        UpdateHeldObject();
    }

    // TODO: override of parent AS
    UFUNCTION(BlueprintOverride)
    ECollisionChannel GetThirdPersonTraceParams(FVector& traceOrigin, float32& traceRadius) {
        const FName CameraSocketName = bRightShoulder ? n"TP_CameraTrace_R" : n"TP_CameraTrace_L";
        traceOrigin = Mesh.GetSocketLocation(CameraSocketName);
        traceRadius = 15.0f; // TODO: magic num

        return ECollisionChannel::ECC_Camera;
    }

    // TODO: override of parent AS
    UFUNCTION(BlueprintOverride)
    FTransform GetThirdPersonPivotTarget() {
        return FTransform(GetActorRotation(), (Mesh.GetSocketLocation(n"Head") + Mesh.GetSocketLocation(n"root")) / 2.0f, FVector::OneVector);
    }

    // TODO: override of parent AS
    UFUNCTION(BlueprintOverride)
    FVector GetFirstPersonCameraTarget() {
        return Mesh.GetSocketLocation(n"FP_Camera");
    }

    UFUNCTION(BlueprintOverride)
    protected void Tick(float deltaSeconds) {
        UpdateHeldObjectAnimations();
    }

    UFUNCTION(BlueprintOverride)
    protected void BeginPlay() {
        UpdateHeldObject();
    }

    // TODO: override of parent AS
    UFUNCTION(BlueprintOverride)
    protected void OnOverlayStateChanged(EALSOverlayState previousState) {
        OnOverlayStateChanged_Super(previousState);
        UpdateHeldObject();
    }

    UFUNCTION(BlueprintEvent, Category = "ALS|HeldObject")
    protected void UpdateHeldObjectAnimations() {}
}
