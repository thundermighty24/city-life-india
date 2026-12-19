#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "CityLifeIndiaMissionDirector.generated.h"

class UStaticMeshComponent;

UCLASS()
class CITYLIFEINDIA_API ACityLifeIndiaMissionDirector : public AActor
{
    GENERATED_BODY()

public:
    ACityLifeIndiaMissionDirector();

    virtual void Tick(float DeltaSeconds) override;

private:
    enum class EDeliveryStage : uint8
    {
        WaitingForPickup,
        DeliveringToHarbour,
        Completed
    };

    UPROPERTY(VisibleAnywhere, Category = "Mission")
    TObjectPtr<UStaticMeshComponent> PickupMarker;

    UPROPERTY(VisibleAnywhere, Category = "Mission")
    TObjectPtr<UStaticMeshComponent> HarbourMarker;

    EDeliveryStage DeliveryStage = EDeliveryStage::WaitingForPickup;
    float ElapsedTime = 0.0f;
    bool bShownPickupMessage = false;
    bool bShownDeliveryMessage = false;
    bool bInitializedPlayerObjective = false;

    const FVector PickupLocation = FVector(560.0f, -520.0f, 100.0f);
    const FVector HarbourLocation = FVector(-720.0f, 2220.0f, 100.0f);
};
