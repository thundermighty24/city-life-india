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

    virtual void BeginPlay() override;

    void AddCash(int32 Amount);
    void SetMissionObjective(const FString& NewObjective);
    void CompleteHarbourMission(int32 Reward);
    void CompleteMarketMission(int32 Reward);
    void SaveProgress();
    void LoadProgress();

    int32 GetCashBalance() const;
    const FString& GetMissionObjective() const;
    bool HasCompletedHarbourMission() const;
    bool HasCompletedMarketMission() const;
    int32 GetProgressRevision() const;

private:
    UPROPERTY(VisibleAnywhere, Category = "Progression")
    int32 CashBalance = 0;

    UPROPERTY(VisibleAnywhere, Category = "Mission")
    FString MissionObjective = TEXT("Find the parcel near the bus stop.");

    UPROPERTY(VisibleAnywhere, Category = "Mission")
    bool bHarbourMissionComplete = false;

    UPROPERTY(VisibleAnywhere, Category = "Mission")
    bool bMarketMissionComplete = false;

    int32 ProgressRevision = 0;

    static const FString SaveSlotName;
};
