UCLASS(Abstract)
class UMantleAssetResolverBase : UObject {

    FALSMantleAssetAS GetMantleAsset(EALSMantleType MantleType, EALSOverlayState CurrentOverlayState) {
        return FALSMantleAssetAS();
    }
}