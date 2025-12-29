class UHeldObjectComponent : USceneComponent {

    // -------------------- Properties --------------------

    UPROPERTY() USkeletalMesh RifleMesh;
    UPROPERTY() USkeletalMesh PistolMesh;
    UPROPERTY() USkeletalMesh BowMesh;

    UPROPERTY() UStaticMesh TorchMesh;
    UPROPERTY() UStaticMesh BinocularsMesh;
    UPROPERTY() UStaticMesh BoxMesh;
    UPROPERTY() UStaticMesh BarrelMesh;

    UPROPERTY() TSubclassOf<UBowAnim> BowAnimClass;

    // -------------------- Variables --------------------

    private USkeletalMeshComponent ObjectSkeletalMesh;
    private UStaticMeshComponent ObjectStaticMesh;

    private ATempBaseCharacter OwnerCharacter; // TODO: ACharacter

    // -------------------- Functions --------------------

    UFUNCTION(BlueprintOverride)
    void BeginPlay() {
        OwnerCharacter = Cast<ATempBaseCharacter>(GetOwner());
        ObjectSkeletalMesh = USkeletalMeshComponent::Create(GetOwner());
        ObjectSkeletalMesh.AttachToComponent(this);
        ObjectStaticMesh = UStaticMeshComponent::Create(GetOwner());
        ObjectStaticMesh.AttachToComponent(this);

        UpdateHeldObject();
    }

    UFUNCTION(BlueprintOverride)
    void Tick(float DeltaSeconds) { UpdateHeldObjectAnimations(); }

    void ClearHeldObject() {
        ObjectStaticMesh.SetStaticMesh(nullptr);
        ObjectSkeletalMesh.SetSkeletalMeshAsset(nullptr);
        ObjectSkeletalMesh.SetAnimInstanceClass(nullptr);
    }

    void UpdateHeldObject() {
        switch (OwnerCharacter.OverlayState) {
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
        if (OwnerCharacter.OverlayState == EALSOverlayState::Bow) {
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

        this.AttachToComponent(OwnerCharacter.Mesh, AttachBone, EAttachmentRule::SnapToTarget);
        this.SetRelativeLocation(Offset);
    }
}
