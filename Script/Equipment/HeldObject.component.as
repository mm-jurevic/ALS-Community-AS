class UHeldObjectComponent : UActorComponent {

    access PrivateSet = private, *(readonly);

    // -------------------- Properties --------------------

    UPROPERTY() TSubclassOf<UDefaultOverlayAnim> DefaultOverlayAnimClass;
    UPROPERTY() TSubclassOf<UPistol2HOverlayAnim> Pistol2HOverlayAnimClass;
    UPROPERTY() TSubclassOf<UPistol1HOverlayAnim> Pistol1HOverlayAnimClass;
    UPROPERTY() TSubclassOf<URifleOverlayAnim> RifleOverlayAnimClass;
    UPROPERTY() TSubclassOf<UBowOverlayAnim> BowOverlayAnimClass;
    UPROPERTY() TSubclassOf<UTorchOverlayAnim> TorchOverlayAnimClass;
    UPROPERTY() TSubclassOf<UBinocularsOverlayAnim> BinocularsOverlayAnimClass;
    UPROPERTY() TSubclassOf<UBoxOverlayAnim> BoxOverlayAnimClass;
    UPROPERTY() TSubclassOf<UBarrelOverlayAnim> BarrelOverlayAnimClass;
    UPROPERTY() TSubclassOf<UMasculineOverlayAnim> MasculineOverlayAnimClass;
    UPROPERTY() TSubclassOf<UFeminineOverlayAnim> FeminineOverlayAnimClass;
    UPROPERTY() TSubclassOf<UHandsTiedOverlayAnim> HandsTiedOverlayAnimClass;
    UPROPERTY() TSubclassOf<UInjuredOverlayAnim> InjuredOverlayAnimClass;

    UPROPERTY() USkeletalMesh RifleMesh;
    UPROPERTY() USkeletalMesh PistolMesh;
    UPROPERTY() USkeletalMesh BowMesh;

    UPROPERTY() UStaticMesh TorchMesh;
    UPROPERTY() UStaticMesh BinocularsMesh;
    UPROPERTY() UStaticMesh BoxMesh;
    UPROPERTY() UStaticMesh BarrelMesh;

    UPROPERTY() TSubclassOf<UBowAnim> BowAnimClass;

    // -------------------- Variables --------------------

    UPROPERTY(Replicated, ReplicationCondition = SkipOwner, ReplicatedUsing = OnRep_OverlayState, Category = "ALS|State Values")
    access: PrivateSet EALSOverlayState OverlayState = EALSOverlayState::Default;

    int32 OverlayOverrideState = 0;

    private USceneComponent HeldObjectRootComponent;
    private USkeletalMeshComponent ObjectSkeletalMesh;
    private UStaticMeshComponent ObjectStaticMesh;

    private ACharacter OwnerCharacter;

    default bReplicates = true;

    // -------------------- Functions --------------------

    void InitComponent() {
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
    void Tick(float DeltaSeconds) { UpdateHeldObjectAnimations(); }

    void ClearHeldObject() {
        ObjectStaticMesh.SetStaticMesh(nullptr);
        ObjectSkeletalMesh.SetSkeletalMeshAsset(nullptr);
        ObjectSkeletalMesh.SetAnimInstanceClass(nullptr);
    }

    void UpdateOverlayLinkedAnimation() {
        TSubclassOf<UOverlayBaseAnim> OverlayAnimClass;
        switch (OverlayState) {
        case EALSOverlayState::PistolOneHanded:
            OverlayAnimClass = Pistol1HOverlayAnimClass;
            break;
        case EALSOverlayState::PistolTwoHanded:
            OverlayAnimClass = Pistol2HOverlayAnimClass;
            break;
        case EALSOverlayState::Rifle:
            OverlayAnimClass = RifleOverlayAnimClass;
            break;
        case EALSOverlayState::Bow:
            OverlayAnimClass = BowOverlayAnimClass;
            break;
        case EALSOverlayState::Torch:
            OverlayAnimClass = TorchOverlayAnimClass;
            break;
        case EALSOverlayState::Binoculars:
            OverlayAnimClass = BinocularsOverlayAnimClass;
            break;
        case EALSOverlayState::Box:
            OverlayAnimClass = BoxOverlayAnimClass;
            break;
        case EALSOverlayState::Barrel:
            OverlayAnimClass = BarrelOverlayAnimClass;
            break;
        case EALSOverlayState::Masculine:
            OverlayAnimClass = MasculineOverlayAnimClass;
            break;
        case EALSOverlayState::Feminine:
            OverlayAnimClass = FeminineOverlayAnimClass;
            break;
        case EALSOverlayState::HandsTied:
            OverlayAnimClass = HandsTiedOverlayAnimClass;
            break;
        case EALSOverlayState::Injured:
            OverlayAnimClass = InjuredOverlayAnimClass;
            break;
        default:
            OverlayAnimClass = DefaultOverlayAnimClass;
        }

        OwnerCharacter.Mesh.LinkAnimClassLayers(OverlayAnimClass);
    }

    void UpdateHeldObject() {
        switch (OverlayState) {
        case EALSOverlayState::Default:
        case EALSOverlayState::Masculine:
        case EALSOverlayState::Feminine:
        case EALSOverlayState::Injured:
        case EALSOverlayState::HandsTied:
            ClearHeldObject();
            break;

        case EALSOverlayState::Rifle:
            AttachToHand(NewSkeletalMesh = RifleMesh);
            break;

        case EALSOverlayState::PistolOneHanded:
        case EALSOverlayState::PistolTwoHanded:
            AttachToHand(NewSkeletalMesh = PistolMesh);
            break;

        case EALSOverlayState::Bow:
            AttachToHand(NewSkeletalMesh = BowMesh, NewAnimClass = BowAnimClass, bLeftHand = true);
            break;

        case EALSOverlayState::Torch:
            AttachToHand(NewStaticMesh = TorchMesh, bLeftHand = true);
            break;

        case EALSOverlayState::Binoculars:
            AttachToHand(NewStaticMesh = BinocularsMesh);
            break;

        case EALSOverlayState::Box:
            AttachToHand(NewStaticMesh = BoxMesh);
            break;

        case EALSOverlayState::Barrel:
            AttachToHand(NewStaticMesh = BarrelMesh, bLeftHand = true);
            break;
        }
    }

    void UpdateHeldObjectAnimations() {
        if (OverlayState == EALSOverlayState::Bow) {
            auto BowAnim = Cast<UBowAnim>(ObjectSkeletalMesh.GetAnimInstance());
            if (BowAnim.isValid()) {
                BowAnim.DrawTime = OwnerCharacter.GetAnimCurveValue(n"Enable_SpineRotation");
            }
        }
    }

    void AttachToHand(UStaticMesh NewStaticMesh = nullptr, USkeletalMesh NewSkeletalMesh = nullptr, UClass NewAnimClass = nullptr, bool bLeftHand = false, FVector Offset = FVector::ZeroVector) {
        ClearHeldObject();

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

    void SetOverlayState(EALSOverlayState NewState, bool bForce = false) {
        if (bForce || OverlayState != NewState) {
            const EALSOverlayState Prev = OverlayState;
            OverlayState = NewState;
            OnOverlayStateChanged(Prev);

            if (OwnerCharacter.GetLocalRole() == ENetRole::ROLE_AutonomousProxy) {
                Server_SetOverlayState(NewState, bForce);
            }
        }
    }

    UFUNCTION(Server)
    void Server_SetOverlayState(EALSOverlayState NewState, bool bForce) { SetOverlayState(NewState, bForce); }

    protected void OnOverlayStateChanged(EALSOverlayState PreviousState) {
        UpdateOverlayLinkedAnimation();
        UpdateHeldObject();
    }

    UFUNCTION()
    protected void OnRep_OverlayState(EALSOverlayState PrevOverlayState) { OnOverlayStateChanged(PrevOverlayState); }
}
