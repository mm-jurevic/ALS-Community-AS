UCLASS(Abstract)
class UMantleAssetResolverBase : UObject {

    // UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Mantle System")
    FALSMantleAssetAS GetMantleAsset(EALSMantleType mantleType, EALSOverlayState currentOverlayState) {
        return FALSMantleAssetAS();
    }
}