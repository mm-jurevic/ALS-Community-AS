enum EALSOverlayState {
    Default,
    Masculine,
    Feminine,
    Injured,
    HandsTied,
    Rifle,
    PistolOneHanded,
    PistolTwoHanded,
    Bow,
    Torch,
    Binoculars,
    Box,
    Barrel,
}

namespace OverlayState {

    const OverlayStateEnumHelper Helper = OverlayStateEnumHelper();

    int Num() { return Helper.Num(); }
    TArray<EALSOverlayState> Entries() { return Helper.Entries(); }
    const FText LocalizedName(EALSOverlayState EnumEntry) { return Helper.LocalizedName(EnumEntry); }
    const FString NameStr(const EALSOverlayState EnumEntry) { return Helper.NameStr(EnumEntry); }
    const FName Name(const EALSOverlayState EnumEntry) { return Helper.Name(EnumEntry); }
    const FText GetDisplayNameTextByValue(int Value) { return Helper.GetDisplayNameTextByValue(Value); }
    const FText GetDisplayNameTextByIndex(int Value) { return Helper.GetDisplayNameTextByIndex(Value); }

    struct OverlayStateEnumHelper {

        private UEnum EnumClass = Cast<UEnum>(FindObject("/Script/Angelscript.EALSOverlayState"));
        private TArray<EALSOverlayState> EntriesList = MakeEntries();

        int Num() const {
            // NumEnums() - 1 in order to not generate an entry for EState_Max
            return EnumClass.NumEnums() - 1;
        }

        TArray<EALSOverlayState> Entries() const { return EntriesList; }
        const FText LocalizedName(const EALSOverlayState EnumEntry) const { return GetDisplayNameTextByIndex(EnumClass.GetIndexByNameString(NameStr(EnumEntry))); }
        const FString NameStr(const EALSOverlayState EnumEntry) const { return f"{EnumEntry :n}"; }
        const FName Name(const EALSOverlayState EnumEntry) const { return FName(NameStr(EnumEntry)); }
        const FText GetDisplayNameTextByValue(int Value) const { return EnumClass.GetDisplayNameTextByValue(Value); }
        const FText GetDisplayNameTextByIndex(int Index) const { return EnumClass.GetDisplayNameTextByIndex(Index); }

        private TArray<EALSOverlayState> MakeEntries() const {
            TArray<EALSOverlayState> Result;
            for (uint8 i = 0; i < uint8(Num()); i++) {
                Result.Add(EALSOverlayState(i));
            }

            return Result;
        }
    }
} // namespace OverlayState
