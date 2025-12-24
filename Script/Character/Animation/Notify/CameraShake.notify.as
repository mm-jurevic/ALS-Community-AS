/**
 * Generic camera shake animation notify for pawns with controller enabled
 */
class CameraShakeNotify : UAnimNotify {

    // ---------------- Properties ------------------------

    UPROPERTY()
    TSubclassOf<UCameraShakeBase> ShakeClass;

    UPROPERTY()
    float Scale = 1.0;

    // ---------------- Functions ------------------------

    UFUNCTION(BlueprintOverride)
    bool Notify(USkeletalMeshComponent meshComp, UAnimSequenceBase animation, FAnimNotifyEventReference eventReference) const {
        if (!ShakeClass.IsValid())
            return true;

        APawn OwnerPawn = Cast<APawn>(meshComp.GetOwner());
        if (OwnerPawn.isValid()) {

            APlayerController OwnerController = Cast<APlayerController>(OwnerPawn.GetController());
            if (OwnerController.isValid()) {
                OwnerController.ClientStartCameraShake(ShakeClass, Scale);
            }
        }

        return true;
    }
}
