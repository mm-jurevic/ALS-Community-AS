struct FComponentAndTransform {

    UPROPERTY(EditAnywhere, Category = "Character Struct Library")
    FTransform Transform = FTransform::Identity;

    UPROPERTY(EditAnywhere, Category = "Character Struct Library")
    UPrimitiveComponent Component = nullptr;
};
