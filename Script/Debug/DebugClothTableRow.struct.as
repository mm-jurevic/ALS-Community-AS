struct FDebugClothTableRow {
    UPROPERTY() FLinearColor SkinColor = FLinearColor(0.761, 0.376, 0.25, 1);
    UPROPERTY() FLinearColor GlovesColor = FLinearColor(0.026, 0.026, 0.026, 1);
    UPROPERTY() FLinearColor ShoesColor = FLinearColor(0.75, 0.75, 0.75, 1);
    UPROPERTY() FLinearColor PantsColor = FLinearColor(0, 0.5, 0.099, 1);
    UPROPERTY() FLinearColor ShirtColor = FLinearColor::Black;

    UPROPERTY() bool bShoes = true;
    UPROPERTY() bool bGloves = true;

    UPROPERTY() int ShirtType = 2;
    UPROPERTY() int PantsType = 2;
}