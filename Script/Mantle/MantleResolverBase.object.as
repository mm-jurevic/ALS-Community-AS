UCLASS(Abstract)
class UMantleAssetResolverBase {

    FALSMantleAssetAS GetMantleAsset(EALSMantleType MantleType, EALSOverlayState CurrentOverlayState) {
        return FALSMantleAssetAS();
    }
}