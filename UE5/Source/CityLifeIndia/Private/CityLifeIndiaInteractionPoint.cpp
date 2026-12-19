#include "CityLifeIndiaInteractionPoint.h"

#include "Components/SceneComponent.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/Engine.h"
#include "Engine/StaticMesh.h"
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
    const FLinearColor& MarkerColor)
{
    DisplayName = InDisplayName;
    InteractionType = InType;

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
    switch (InteractionType)
    {
    case ECityLifeInteractionType::ShopCounter:
        Message = FString::Printf(TEXT("%s: Shop counter reached. Purchases and inventory are coming in a later gameplay milestone."), *DisplayName);
        break;
    case ECityLifeInteractionType::FriendlyNpc:
        Message = FString::Printf(TEXT("%s: Namaskaram! Welcome to our coastal town."), *DisplayName);
        break;
    case ECityLifeInteractionType::NoticeBoard:
        Message = FString::Printf(TEXT("%s: Check your current objective and follow the coloured mission marker."), *DisplayName);
        break;
    }

    GEngine->AddOnScreenDebugMessage(-1, 4.0f, FColor::Cyan, Message);
    return true;
}
