#include "CityLifeIndiaInteractionPoint.h"

#include "Components/SceneComponent.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/Engine.h"
#include "Engine/StaticMesh.h"
#include "GameFramework/Pawn.h"
#include "GameFramework/Controller.h"
#include "CityLifeIndiaPlayerState.h"
#include "Materials/MaterialInterface.h"
#include "Materials/MaterialInstanceDynamic.h"
#include "UObject/ConstructorHelpers.h"

ACityLifeIndiaInteractionPoint::ACityLifeIndiaInteractionPoint()
{
    PrimaryActorTick.bCanEverTick = false;
    SceneRoot = CreateDefaultSubobject<USceneComponent>(TEXT("InteractionRoot"));
    SetRootComponent(SceneRoot);

    MarkerVisual = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("InteractionMarker"));
    MarkerVisual->SetupAttachment(SceneRoot);
    MarkerVisual->SetRelativeLocation(FVector(0.0f, 0.0f, 135.0f));
    MarkerVisual->SetRelativeScale3D(FVector(0.22f, 0.22f, 0.38f));
    MarkerVisual->SetCollisionEnabled(ECollisionEnabled::NoCollision);
    MarkerVisual->SetCastShadow(false);

    static ConstructorHelpers::FObjectFinder<UStaticMesh> MarkerMesh(TEXT("/Engine/BasicShapes/Cylinder.Cylinder"));
    if (MarkerMesh.Succeeded())
    {
        MarkerVisual->SetStaticMesh(MarkerMesh.Object);
    }

    // Unreal ConstructorHelpers must only be used while the actor is being constructed.
    static ConstructorHelpers::FObjectFinder<UMaterialInterface> MaterialFinder(TEXT("/Engine/BasicShapes/BasicShapeMaterial"));
    if (MaterialFinder.Succeeded())
    {
        MarkerMaterial = UMaterialInstanceDynamic::Create(MaterialFinder.Object, this);
        if (MarkerMaterial)
        {
            MarkerVisual->SetMaterial(0, MarkerMaterial);
        }
    }
}

void ACityLifeIndiaInteractionPoint::ConfigureInteraction(
    const FString& InDisplayName,
    ECityLifeInteractionType InType,
    const FLinearColor& MarkerColor,
    const FString& InPurchaseItemName,
    int32 InItemPrice,
    int32 InHealthRestore)
{
    DisplayName = InDisplayName;
    InteractionType = InType;
    PurchaseItemName = InPurchaseItemName;
    ItemPrice = InItemPrice;
    HealthRestore = InHealthRestore;

    if (MarkerMaterial)
    {
        MarkerMaterial->SetVectorParameterValue(TEXT("Color"), MarkerColor);
        MarkerMaterial->SetVectorParameterValue(TEXT("BaseColor"), MarkerColor);
    }
}

bool ACityLifeIndiaInteractionPoint::Interact(AActor* InteractingActor) const
{
    if (!IsValid(InteractingActor) || !GEngine)
    {
        return false;
    }

    FString Message;
    FColor MessageColor = FColor::Cyan;
    switch (InteractionType)
    {
    case ECityLifeInteractionType::ShopCounter:
    {
        APawn* InteractingPawn = Cast<APawn>(InteractingActor);
        AController* Controller = InteractingPawn ? InteractingPawn->GetController() : nullptr;
        ACityLifeIndiaPlayerState* PlayerState = Controller
            ? Cast<ACityLifeIndiaPlayerState>(Controller->PlayerState)
            : nullptr;

        if (!PlayerState || ItemPrice <= 0 || HealthRestore <= 0)
        {
            Message = FString::Printf(TEXT("%s: Welcome! No item is available at this counter yet."), *DisplayName);
            break;
        }

        const ECityLifePurchaseResult PurchaseResult =
            PlayerState->TryPurchaseHealthItem(PurchaseItemName, ItemPrice, HealthRestore);
        switch (PurchaseResult)
        {
        case ECityLifePurchaseResult::Purchased:
            MessageColor = FColor::Green;
            Message = FString::Printf(TEXT("Purchased %s for Rs. %d. Health: %d/%d. Remaining cash: Rs. %d."),
                *PurchaseItemName, ItemPrice, PlayerState->GetHealth(), PlayerState->GetMaxHealth(), PlayerState->GetCashBalance());
            break;
        case ECityLifePurchaseResult::InsufficientFunds:
            MessageColor = FColor::Red;
            Message = FString::Printf(TEXT("%s: Not enough cash. You need Rs. %d."), *DisplayName, ItemPrice);
            break;
        case ECityLifePurchaseResult::AlreadyAtFullHealth:
            Message = TEXT("Health is already full. Save your money for later!");
            break;
        default:
            Message = FString::Printf(TEXT("%s: This item is currently unavailable."), *DisplayName);
            break;
        }
        break;
    }
    case ECityLifeInteractionType::FriendlyNpc:
        Message = FString::Printf(TEXT("%s: Namaskaram! Welcome to our coastal town."), *DisplayName);
        break;
    case ECityLifeInteractionType::NoticeBoard:
        Message = FString::Printf(TEXT("%s: Check your current objective and follow the coloured mission marker."), *DisplayName);
        break;
    }

    GEngine->AddOnScreenDebugMessage(-1, 4.0f, MessageColor, Message);
    return true;
}
