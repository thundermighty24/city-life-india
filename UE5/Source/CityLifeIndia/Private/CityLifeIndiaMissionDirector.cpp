#include "CityLifeIndiaMissionDirector.h"

#include "CityLifeIndiaPlayerState.h"
#include "Components/SceneComponent.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/Engine.h"
#include "Engine/StaticMesh.h"
#include "GameFramework/Pawn.h"
#include "GameFramework/PlayerController.h"
#include "Materials/MaterialInterface.h"
#include "Materials/MaterialInstanceDynamic.h"
#include "UObject/ConstructorHelpers.h"

ACityLifeIndiaMissionDirector::ACityLifeIndiaMissionDirector()
{
    PrimaryActorTick.bCanEverTick = true;
    USceneComponent* SceneRoot = CreateDefaultSubobject<USceneComponent>(TEXT("MissionRoot"));
    SetRootComponent(SceneRoot);

    static ConstructorHelpers::FObjectFinder<UStaticMesh> CylinderFinder(TEXT("/Engine/BasicShapes/Cylinder.Cylinder"));
    static ConstructorHelpers::FObjectFinder<UMaterialInterface> MaterialFinder(TEXT("/Engine/BasicShapes/BasicShapeMaterial"));

    auto ConfigureMarker = [this, &CylinderFinder, &MaterialFinder](UStaticMeshComponent* Marker, const FVector& Location, const FLinearColor& Color)
    {
        Marker->SetupAttachment(SceneRoot);
        if (CylinderFinder.Succeeded()) { Marker->SetStaticMesh(CylinderFinder.Object); }
        Marker->SetRelativeLocation(Location);
        Marker->SetRelativeScale3D(FVector(0.48f, 0.48f, 1.65f));
        Marker->SetCollisionEnabled(ECollisionEnabled::NoCollision);
        Marker->SetCastShadow(true);
        if (MaterialFinder.Succeeded())
        {
            UMaterialInstanceDynamic* Material = UMaterialInstanceDynamic::Create(MaterialFinder.Object, this);
            if (Material)
            {
                Material->SetVectorParameterValue(TEXT("Color"), Color);
                Material->SetVectorParameterValue(TEXT("BaseColor"), Color);
                Marker->SetMaterial(0, Material);
            }
        }
    };

    PickupMarker = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("ParcelPickupMarker"));
    ConfigureMarker(PickupMarker, PickupLocation, FLinearColor(0.95f, 0.58f, 0.08f));

    HarbourMarker = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("HarbourDeliveryMarker"));
    ConfigureMarker(HarbourMarker, HarbourLocation, FLinearColor(0.08f, 0.68f, 0.88f));
    HarbourMarker->SetVisibility(false, true);
}

void ACityLifeIndiaMissionDirector::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);
    ElapsedTime += DeltaSeconds;

    if (PickupMarker && PickupMarker->IsVisible())
    {
        FVector MarkerLocation = PickupLocation;
        MarkerLocation.Z += FMath::Sin(ElapsedTime * 2.0f) * 18.0f;
        PickupMarker->SetRelativeLocation(MarkerLocation);
        PickupMarker->AddLocalRotation(FRotator(0.0f, 65.0f * DeltaSeconds, 0.0f));
    }

    if (HarbourMarker && HarbourMarker->IsVisible())
    {
        FVector MarkerLocation = HarbourLocation;
        MarkerLocation.Z += FMath::Sin(ElapsedTime * 2.0f) * 18.0f;
        HarbourMarker->SetRelativeLocation(MarkerLocation);
        HarbourMarker->AddLocalRotation(FRotator(0.0f, 65.0f * DeltaSeconds, 0.0f));
    }

    APlayerController* PlayerController = GetWorld() ? GetWorld()->GetFirstPlayerController() : nullptr;
    APawn* PlayerPawn = PlayerController ? PlayerController->GetPawn() : nullptr;
    ACityLifeIndiaPlayerState* CityPlayerState = PlayerController ? Cast<ACityLifeIndiaPlayerState>(PlayerController->PlayerState) : nullptr;

    if (CityPlayerState && !bInitializedPlayerObjective)
    {
        CityPlayerState->SetMissionObjective(TEXT("Find the parcel near the bus stop."));
        bInitializedPlayerObjective = true;
    }

    if (!PlayerPawn)
    {
        return;
    }

    if (DeliveryStage == EDeliveryStage::WaitingForPickup)
    {
        if (FVector::Dist2D(PlayerPawn->GetActorLocation(), PickupLocation) <= 260.0f)
        {
            DeliveryStage = EDeliveryStage::DeliveringToHarbour;
            PickupMarker->SetVisibility(false, true);
            HarbourMarker->SetVisibility(true, true);

            if (CityPlayerState)
            {
                CityPlayerState->SetMissionObjective(TEXT("Deliver the harbour parcel to the Old Pier."));
            }

            if (!bShownPickupMessage && GEngine)
            {
                GEngine->AddOnScreenDebugMessage(-1, 7.0f, FColor::Yellow, TEXT("MISSION STARTED: Deliver the harbour parcel to the Old Pier."));
                bShownPickupMessage = true;
            }
        }
    }
    else if (DeliveryStage == EDeliveryStage::DeliveringToHarbour)
    {
        if (FVector::Dist2D(PlayerPawn->GetActorLocation(), HarbourLocation) <= 300.0f)
        {
            DeliveryStage = EDeliveryStage::Completed;
            HarbourMarker->SetVisibility(false, true);

            if (CityPlayerState)
            {
                CityPlayerState->AddCash(500);
                CityPlayerState->SetMissionObjective(TEXT("Mission complete! Harbour parcel delivered. Reward: Rs. 500."));
            }

            if (!bShownDeliveryMessage && GEngine)
            {
                GEngine->AddOnScreenDebugMessage(-1, 9.0f, FColor::Green, TEXT("MISSION COMPLETE: Harbour parcel delivered! Rs. 500 added to your cash."));
                bShownDeliveryMessage = true;
            }
        }
    }
}
