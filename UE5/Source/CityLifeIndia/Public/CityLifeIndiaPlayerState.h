#pragma once

#include "CoreMinimal.h"
#include "GameFramework/PlayerState.h"
#include "CityLifeIndiaPlayerState.generated.h"

UCLASS()
class CITYLIFEINDIA_API ACityLifeIndiaPlayerState : public APlayerState
{
    GENERATED_BODY()

public:
    ACityLifeIndiaPlayerState();

    void AddCash(int32 Amount);
    void SetMissionObjective(const FString& NewObjective);

    int32 GetCashBalance() const;
    const FString& GetMissionObjective() const;

private:
    UPROPERTY(VisibleAnywhere, Category = "Progression")
    int32 CashBalance = 0;

    UPROPERTY(VisibleAnywhere, Category = "Mission")
    FString MissionObjective = TEXT("Find the parcel near the bus stop.");
};
