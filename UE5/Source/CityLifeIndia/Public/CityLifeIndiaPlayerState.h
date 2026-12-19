#pragma once

#include "CoreMinimal.h"
#include "GameFramework/PlayerState.h"
#include "CityLifeIndiaPlayerState.generated.h"

enum class ECityLifePurchaseResult : uint8
{
    Purchased,
    InsufficientFunds,
    AlreadyAtFullHealth,
    NotAvailable
};

UCLASS()
class CITYLIFEINDIA_API ACityLifeIndiaPlayerState : public APlayerState
{
    GENERATED_BODY()

public:
    ACityLifeIndiaPlayerState();

    virtual void BeginPlay() override;
    virtual void Tick(float DeltaSeconds) override;

    void AddCash(int32 Amount);
    ECityLifePurchaseResult TryPurchaseHealthItem(const FString& ItemName, int32 Cost, int32 HealthRestore);
    void ApplyDamage(int32 DamageAmount);
    void SetMissionObjective(const FString& NewObjective);
    void CompleteHarbourMission(int32 Reward);
    void CompleteMarketMission(int32 Reward);
    void CompleteCourierMission(int32 Reward);
    void RaiseWantedLevel(int32 Amount = 1);
    void SaveProgress();
    void LoadProgress();

    int32 GetCashBalance() const;
    int32 GetHealth() const;
    int32 GetMaxHealth() const;
    const FString& GetMissionObjective() const;
    bool HasCompletedHarbourMission() const;
    bool HasCompletedMarketMission() const;
    bool HasCompletedCourierMission() const;
    int32 GetWantedLevel() const;
    int32 GetProgressRevision() const;

private:
    UPROPERTY(VisibleAnywhere, Category = "Progression")
    int32 CashBalance = 0;

    UPROPERTY(VisibleAnywhere, Category = "Player Status")
    int32 Health = 100;

    UPROPERTY(EditDefaultsOnly, Category = "Player Status")
    int32 MaxHealth = 100;

    UPROPERTY(VisibleAnywhere, Category = "Mission")
    FString MissionObjective = TEXT("Find the parcel near the bus stop.");

    UPROPERTY(VisibleAnywhere, Category = "Mission")
    bool bHarbourMissionComplete = false;

    UPROPERTY(VisibleAnywhere, Category = "Mission")
    bool bMarketMissionComplete = false;

    UPROPERTY(VisibleAnywhere, Category = "Mission")
    bool bCourierMissionComplete = false;

    int32 WantedLevel = 0;
    float WantedDecayCountdown = 0.0f;
    int32 ProgressRevision = 0;

    static const FString SaveSlotName;
};
