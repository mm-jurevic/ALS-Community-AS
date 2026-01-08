class UOverlayComponent : UActorComponent {

    access Internal = private, ULocomotionSystemComponent, UDebugComponent;

    default bReplicates = true;

    // -------------------- Properties --------------------

    UPROPERTY(meta = (RequiredAssetDataTags = "RowStructure=/Script/Angelscript.OverlayDataTableRow"), Category = "ALS")
    private UDataTable OverlayData;

    // -------------------- Variables --------------------

    UPROPERTY(NotEditable, Replicated, ReplicationCondition = SkipOwner, ReplicatedUsing = OnRep_OverlayState)
    access:Internal EALSOverlayState OverlayState = EALSOverlayState::Default;

    access:Internal int32 OverlayOverrideState = 0;

    private USceneComponent HeldObjectRootComponent;
    private UStaticMeshComponent ObjectStaticMesh;
    private USkeletalMeshComponent ObjectSkeletalMesh;

    private ACharacter OwnerCharacter = Cast<ACharacter>(GetOwner());

    // -------------------- Functions --------------------

    access:Internal void InitSubcomponents() {
        HeldObjectRootComponent = USceneComponent::Create(GetOwner());
        ObjectStaticMesh = UStaticMeshComponent::Create(GetOwner());
        ObjectSkeletalMesh = USkeletalMeshComponent::Create(GetOwner());
        HeldObjectRootComponent.AttachToComponent(OwnerCharacter.Mesh);
        ObjectSkeletalMesh.AttachToComponent(HeldObjectRootComponent);
        ObjectStaticMesh.AttachToComponent(HeldObjectRootComponent);
    }

    UFUNCTION(BlueprintOverride)
    protected void BeginPlay() {
        if (!ensure(OverlayData.isValid())) {
            printWarning("`OverlayData` is not set");
            return;
        }

        SetOverlayState(OverlayState, true);
    }

    UFUNCTION(BlueprintOverride)
    protected void Tick(float DeltaSeconds) { //
        UpdateHeldObjectAnimations();
    }

    access:Internal void ClearHeldObject() {
        ObjectStaticMesh.SetStaticMesh(nullptr);
        ObjectSkeletalMesh.SetSkeletalMeshAsset(nullptr);
        ObjectSkeletalMesh.SetAnimInstanceClass(nullptr);
    }

    private void UpdateOverlayLinkedAnimation() {
        if (OverlayData.isNotValid())
            return;

        TSubclassOf<UALSCharacterLinkedAnim> OverlayAnimClass;

        FOverlayDataTableRow Row;
        if (OverlayData.FindRow(OverlayState::Name(OverlayState), Row)) {
            OverlayAnimClass = Row.AnimClass;
        }

        OwnerCharacter.Mesh.LinkAnimClassLayers(OverlayAnimClass);
    }

    access:Internal void UpdateHeldObject() {
        if (OverlayData.isNotValid())
            return;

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

    access:Internal void SetOverlayState(EALSOverlayState NewState, bool bForce = false) {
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
