#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "CityLifeIndiaMissionDirector.generated.h"

class UStaticMeshComponent;
class ACityLifeIndiaPlayerState;
class APawn;

UCLASS()
class CITYLIFEINDIA_API ACityLifeIndiaMissionDirector : public AActor
{
    GENERATED_BODY()

public:
    ACityLifeIndiaMissionDirector();

    virtual void Tick(float DeltaSeconds) override;
    bool TryInteract(APawn* InteractingPawn);

private:
    enum class EDeliveryStage : uint8
    {
        WaitingForHarbourPickup,
        DeliveringToHarbour,
        WaitingForMarketPickup,
        DeliveringToMarket,
        WaitingForCourierPickup,
        DeliveringToClinic,
        Completed
    };

    UPROPERTY(VisibleAnywhere, Category = "Mission")
    TObjectPtr<UStaticMeshComponent> PickupMarker;

    UPROPERTY(VisibleAnywhere, Category = "Mission")
    TObjectPtr<UStaticMeshComponent> HarbourMarker;

    UPROPERTY(VisibleAnywhere, Category = "Mission")
    TObjectPtr<UStaticMeshComponent> MarketPickupMarker;

    UPROPERTY(VisibleAnywhere, Category = "Mission")
    TObjectPtr<UStaticMeshComponent> MarketDeliveryMarker;

    UPROPERTY(VisibleAnywhere, Category = "Mission")
    TObjectPtr<UStaticMeshComponent> CourierPickupMarker;

    UPROPERTY(VisibleAnywhere, Category = "Mission")
    TObjectPtr<UStaticMeshComponent> ClinicDeliveryMarker;

    EDeliveryStage DeliveryStage = EDeliveryStage::WaitingForHarbourPickup;
    float ElapsedTime = 0.0f;
    float CourierTimeRemaining = 0.0f;
    int32 LastDisplayedCourierSecond = INDEX_NONE;
    int32 ObservedProgressRevision = INDEX_NONE;

    const FVector PickupLocation = FVector(560.0f, -520.0f, 100.0f);
    const FVector HarbourLocation = FVector(-720.0f, 2220.0f, 100.0f);
    const FVector MarketPickupLocation = FVector(-1720.0f, 520.0f, 100.0f);
    const FVector MarketDeliveryLocation = FVector(-1720.0f, -120.0f, 100.0f);
    const FVector CourierPickupLocation = FVector(2050.0f, -850.0f, 100.0f);
    const FVector ClinicDeliveryLocation = FVector(2740.0f, -1510.0f, 100.0f);

    void SetStage(EDeliveryStage NewStage, ACityLifeIndiaPlayerState* CityPlayerState);
};
