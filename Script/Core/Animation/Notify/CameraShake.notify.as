/**
 * Generic camera shake animation notify for pawns with controller enabled
 */
class UCameraShakeNotify : UAnimNotify {

    UPROPERTY(Category = "ALS") TSubclassOf<UCameraShakeBase> ShakeClass;
    UPROPERTY(Category = "ALS") float Scale = 1.0;

    UFUNCTION(BlueprintOverride)
    bool Notify(USkeletalMeshComponent MeshComp, UAnimSequenceBase Animation, FAnimNotifyEventReference EventReference) const {
        if (!ShakeClass.IsValid())
            return true;

        APawn OwnerPawn = Cast<APawn>(MeshComp.GetOwner());
        if (OwnerPawn.IsValid()) {

            APlayerController OwnerController = Cast<APlayerController>(OwnerPawn.GetController());
            if (OwnerController.IsValid()) {
                OwnerController.ClientStartCameraShake(ShakeClass, Scale);
            }
        }

        return true;
    }
}
