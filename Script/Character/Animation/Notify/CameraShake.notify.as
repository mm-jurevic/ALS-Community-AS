/**
 * Generic camera shake animation notify for pawns with controller enabled
 */
class CameraShakeNotify : UAnimNotify {

    // ---------------- Properties ------------------------

    UPROPERTY() TSubclassOf<UCameraShakeBase> ShakeClass;
    UPROPERTY() float Scale = 1.0;

    // ---------------- Functions ------------------------

    UFUNCTION(BlueprintOverride)
    bool Notify(USkeletalMeshComponent MeshComp, UAnimSequenceBase Animation, FAnimNotifyEventReference EventReference) const {
        if (!ShakeClass.IsValid())
            return true;

        APawn OwnerPawn = Cast<APawn>(MeshComp.GetOwner());
        if (OwnerPawn.isValid()) {

            APlayerController OwnerController = Cast<APlayerController>(OwnerPawn.GetController());
            if (OwnerController.isValid()) {
                OwnerController.ClientStartCameraShake(ShakeClass, Scale);
            }
        }

        return true;
    }
}
