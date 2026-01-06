class UOverlayComponent : UActorComponent {

    access PrivateLocomotion = private, ULocomotionSystemComponent;

    // -------------------- Properties --------------------

    UPROPERTY(meta = (RequiredAssetDataTags = "RowStructure=/Script/Angelscript.OverlayDataTableRow"))
    private UDataTable OverlayData;

    // -------------------- Variables --------------------

    UPROPERTY(Replicated, ReplicationCondition = SkipOwner, ReplicatedUsing = OnRep_OverlayState)
    access:PrivateLocomotion EALSOverlayState OverlayState = EALSOverlayState::Default;

    access:PrivateLocomotion int32 OverlayOverrideState = 0;

    private USceneComponent HeldObjectRootComponent;
    private USkeletalMeshComponent ObjectSkeletalMesh;
    private UStaticMeshComponent ObjectStaticMesh;

    private ACharacter OwnerCharacter;

    default bReplicates = true;

    // -------------------- Functions --------------------

    access:PrivateLocomotion void InitComponent() {
        OwnerCharacter = Cast<ACharacter>(GetOwner());
        HeldObjectRootComponent = USceneComponent::Create(GetOwner());
        ObjectSkeletalMesh = USkeletalMeshComponent::Create(GetOwner());
        ObjectStaticMesh = UStaticMeshComponent::Create(GetOwner());

        HeldObjectRootComponent.AttachToComponent(OwnerCharacter.Mesh);
        ObjectSkeletalMesh.AttachToComponent(HeldObjectRootComponent);
        ObjectStaticMesh.AttachToComponent(HeldObjectRootComponent);

        SetOverlayState(OverlayState, true);
    }

    UFUNCTION(BlueprintOverride)
    protected void Tick(float DeltaSeconds) { //
        UpdateHeldObjectAnimations();
    }

    access:PrivateLocomotion void ClearHeldObject() {
        ObjectStaticMesh.SetStaticMesh(nullptr);
        ObjectSkeletalMesh.SetSkeletalMeshAsset(nullptr);
        ObjectSkeletalMesh.SetAnimInstanceClass(nullptr);
    }

    private void UpdateOverlayLinkedAnimation() {
        TSubclassOf<UALSCharacterLinkedAnim> OverlayAnimClass;

        FOverlayDataTableRow Row;
        if (OverlayData.FindRow(OverlayState::Name(OverlayState), Row)) {
            OverlayAnimClass = Row.AnimClass;
        }

        OwnerCharacter.Mesh.LinkAnimClassLayers(OverlayAnimClass);
    }

    access:PrivateLocomotion void UpdateHeldObject() {
        USkeletalMesh SkeletalMesh;
        UStaticMesh StaticMesh;
        UClass ObjectAnimationClass;
        bool bLeftHand = false;

        FOverlayDataTableRow Row;
        if (OverlayData.FindRow(OverlayState::Name(OverlayState), Row)) {
            SkeletalMesh = Row.ObjectSkeletalMesh;
            StaticMesh = Row.ObjectStaticMesh;
            bLeftHand = Row.bLeftHand;
            ObjectAnimationClass = Row.AnimClass;
        }

        ClearHeldObject();
        AttachToHand(StaticMesh, SkeletalMesh, ObjectAnimationClass, bLeftHand);
    }

    private void UpdateHeldObjectAnimations() {
        if (OverlayState == EALSOverlayState::Bow) {
            auto BowAnim = Cast<UBowAnim>(ObjectSkeletalMesh.GetAnimInstance());
            if (BowAnim.isValid()) {
                BowAnim.DrawTime = OwnerCharacter.GetAnimCurveValue(n"Enable_SpineRotation");
            }
        }
    }

    private void AttachToHand(UStaticMesh NewStaticMesh = nullptr, USkeletalMesh NewSkeletalMesh = nullptr, UClass NewAnimClass = nullptr, bool bLeftHand = false, FVector Offset = FVector::ZeroVector) {
        if (NewStaticMesh.isValid()) {
            ObjectStaticMesh.SetStaticMesh(NewStaticMesh);
        } else if (NewSkeletalMesh.isValid()) {
            ObjectSkeletalMesh.SetSkeletalMeshAsset(NewSkeletalMesh);
            if (NewAnimClass.isValid()) {
                ObjectSkeletalMesh.SetAnimInstanceClass(NewAnimClass);
            }
        }

        FName AttachBone;
        if (bLeftHand) {
            AttachBone = n"VB LHS_ik_hand_gun";
        } else {
            AttachBone = n"VB RHS_ik_hand_gun";
        }

        HeldObjectRootComponent.AttachToComponent(OwnerCharacter.Mesh, AttachBone, EAttachmentRule::SnapToTarget);
        HeldObjectRootComponent.SetRelativeLocation(Offset);
    }

    access:PrivateLocomotion void SetOverlayState(EALSOverlayState NewState, bool bForce = false) {
        if (bForce || OverlayState != NewState) {
            const EALSOverlayState Prev = OverlayState;
            OverlayState = NewState;
            OnOverlayStateChanged(Prev);

            if (OwnerCharacter.GetLocalRole() == ENetRole::ROLE_AutonomousProxy) {
                Server_SetOverlayState(NewState, bForce);
            }
        }
    }

    private void OnOverlayStateChanged(EALSOverlayState PreviousState) {
        UpdateOverlayLinkedAnimation();
        UpdateHeldObject();
    }

    UFUNCTION(Server)
    private void Server_SetOverlayState(EALSOverlayState NewState, bool bForce) { SetOverlayState(NewState, bForce); }

    UFUNCTION()
    private void OnRep_OverlayState(EALSOverlayState PrevOverlayState) { OnOverlayStateChanged(PrevOverlayState); }
}
