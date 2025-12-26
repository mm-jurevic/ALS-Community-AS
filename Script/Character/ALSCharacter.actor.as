UCLASS()
class AALSCharacterAS : AALSBaseCharacter {

    // -------------------- Properties --------------------

    // TODO: Move to Equipment component
    UPROPERTY(DefaultComponent, Attach = CharacterMesh0, EditAnywhere, BlueprintReadWrite, Category = "ALS|Component")
    USceneComponent HeldObjectRoot;

    // TODO: Move to Equipment component
    UPROPERTY(DefaultComponent, Attach = HeldObjectRoot, EditAnywhere, BlueprintReadWrite, Category = "ALS|Component")
    USkeletalMeshComponent SkeletalMesh;

    // TODO: Move to Equipment component
    UPROPERTY(DefaultComponent, Attach = HeldObjectRoot, EditAnywhere, BlueprintReadWrite, Category = "ALS|Component")
    UStaticMeshComponent StaticMesh;

    // Get Up Animations TODO: Move to Ragdoll component
    UPROPERTY(Category = Ragdoll) FGetUpAnimations GetUpAnimations;

    // Get Up Animations TODO: Move to Roll component
    UPROPERTY(Category = Roll) FRollAnimations RollAnimations;

    // -------------------- Variables --------------------

    private bool bNeedsColorReset = false;

    // -------------------- Defaults --------------------

    default AIControllerClass = AALSAIController;

    // -------------------- Functions --------------------

    // TODO: Move to Equipment component
    UFUNCTION(BlueprintEvent, Category = "ALS|HeldObject")
    void UpdateHeldObject() { /** Implemented on BP to update held objects */ }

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
        } else if (newSkeletalMesh.isValid()) {
            SkeletalMesh.SetSkeletalMeshAsset(newSkeletalMesh);
            if (newAnimClass.isValid()) {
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
    FTransform GetThirdPersonPivotTarget() { return FTransform(GetActorRotation(), (Mesh.GetSocketLocation(n"Head") + Mesh.GetSocketLocation(n"root")) / 2.0f, FVector::OneVector); }

    // TODO: override of parent AS
    UFUNCTION(BlueprintOverride)
    FVector GetFirstPersonCameraTarget() { return Mesh.GetSocketLocation(n"FP_Camera"); }

    UFUNCTION(BlueprintOverride)
    protected void Tick(float deltaSeconds) { UpdateHeldObjectAnimations(); }

    UFUNCTION(BlueprintOverride)
    protected void BeginPlay() { UpdateHeldObject(); }

    // TODO: override of parent AS
    UFUNCTION(BlueprintOverride)
    protected void OnOverlayStateChanged(EALSOverlayState previousState) {
        OnOverlayStateChanged_Super(previousState);
        UpdateHeldObject();
    }

    UFUNCTION(BlueprintEvent, Category = "ALS|HeldObject")
    protected void UpdateHeldObjectAnimations() {}

    // TODO: move to Ragdoll component
    UFUNCTION(BlueprintOverride)
    UAnimMontage GetGetUpAnimation(bool bRagdollFaceUpState) {
        switch (OverlayState) {
        case EALSOverlayState::Default:
        case EALSOverlayState::Masculine:
        case EALSOverlayState::Feminine:
            return bRagdollFaceUpState ? GetUpAnimations.GetUpBack_Default : GetUpAnimations.GetUpFront_Default;

        case EALSOverlayState::Rifle:
        case EALSOverlayState::PistolOneHanded:
        case EALSOverlayState::PistolTwoHanded:
        case EALSOverlayState::Binoculars:
            return bRagdollFaceUpState ? GetUpAnimations.GetUpBack_RH : GetUpAnimations.GetUpFront_RH;

        case EALSOverlayState::Injured:
        case EALSOverlayState::Bow:
        case EALSOverlayState::Torch:
        case EALSOverlayState::Barrel:
            return bRagdollFaceUpState ? GetUpAnimations.GetUpBack_LH : GetUpAnimations.GetUpFront_LH;

        case EALSOverlayState::HandsTied:
        case EALSOverlayState::Box:
            return bRagdollFaceUpState ? GetUpAnimations.GetUpBack_2H : GetUpAnimations.GetUpFront_2H;
        }
    }

    // TODO: move to Roll component
    UFUNCTION(BlueprintOverride)
    UAnimMontage GetRollAnimation() {
        switch (OverlayState) {
        case EALSOverlayState::Default:
        case EALSOverlayState::Masculine:
        case EALSOverlayState::Feminine:
            return RollAnimations.LandRoll_Default;

        case EALSOverlayState::Injured:
        case EALSOverlayState::Bow:
        case EALSOverlayState::Torch:
        case EALSOverlayState::Barrel:
            return RollAnimations.LandRoll_LH;

        case EALSOverlayState::HandsTied:
        case EALSOverlayState::Rifle:
        case EALSOverlayState::Binoculars:
        case EALSOverlayState::Box:
            return RollAnimations.LandRoll_2H;

        case EALSOverlayState::PistolOneHanded:
        case EALSOverlayState::PistolTwoHanded:
            return RollAnimations.LandRoll_RH;
        }
    }
}
