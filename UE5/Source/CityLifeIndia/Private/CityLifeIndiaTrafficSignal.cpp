#include "CityLifeIndiaTrafficSignal.h"

#include "Components/SceneComponent.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/StaticMesh.h"
#include "Materials/MaterialInterface.h"
#include "Materials/MaterialInstanceDynamic.h"
#include "UObject/ConstructorHelpers.h"

ACityLifeIndiaTrafficSignal::ACityLifeIndiaTrafficSignal()
{
    PrimaryActorTick.bCanEverTick = true;

    SceneRoot = CreateDefaultSubobject<USceneComponent>(TEXT("TrafficSignalRoot"));
    SetRootComponent(SceneRoot);

    static ConstructorHelpers::FObjectFinder<UStaticMesh> CubeFinder(TEXT("/Engine/BasicShapes/Cube.Cube"));
    static ConstructorHelpers::FObjectFinder<UStaticMesh> SphereFinder(TEXT("/Engine/BasicShapes/Sphere.Sphere"));
    static ConstructorHelpers::FObjectFinder<UMaterialInterface> MaterialFinder(TEXT("/Engine/BasicShapes/BasicShapeMaterial"));

    auto ConfigurePart = [this, &CubeFinder, &SphereFinder, &MaterialFinder](UStaticMeshComponent* Part, const FVector& Location, const FVector& Scale, const FLinearColor& Color, bool bLamp)
    {
        Part->SetupAttachment(SceneRoot);
        if (bLamp)
        {
            if (SphereFinder.Succeeded()) { Part->SetStaticMesh(SphereFinder.Object); }
        }
        else if (CubeFinder.Succeeded())
        {
            Part->SetStaticMesh(CubeFinder.Object);
        }
        Part->SetRelativeLocation(Location);
        Part->SetRelativeScale3D(Scale);
        Part->SetCollisionEnabled(ECollisionEnabled::NoCollision);
        Part->SetCastShadow(true);

        if (MaterialFinder.Succeeded())
        {
            UMaterialInstanceDynamic* Material = UMaterialInstanceDynamic::Create(MaterialFinder.Object, this);
            if (Material)
            {
                Material->SetVectorParameterValue(TEXT("Color"), Color);
                Material->SetVectorParameterValue(TEXT("BaseColor"), Color);
                Part->SetMaterial(0, Material);
            }
        }
    };

    PoleVisual = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("SignalPole"));
    ConfigurePart(PoleVisual, FVector(0.0f, 0.0f, 155.0f), FVector(0.16f, 0.16f, 3.1f), FLinearColor(0.18f, 0.19f, 0.20f), false);

    SignalHeadVisual = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("SignalHead"));
    ConfigurePart(SignalHeadVisual, FVector(0.0f, 0.0f, 370.0f), FVector(0.58f, 0.30f, 1.05f), FLinearColor(0.035f, 0.04f, 0.045f), false);

    const FVector EastWestBase(0.0f, -18.0f, 438.0f);
    const FVector NorthSouthBase(0.0f, 18.0f, 438.0f);
    const FLinearColor RedColor(0.85f, 0.035f, 0.025f);
    const FLinearColor AmberColor(0.95f, 0.48f, 0.025f);
    const FLinearColor GreenColor(0.04f, 0.78f, 0.12f);

    EastWestRedLamp = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("EastWestRedLamp"));
    ConfigurePart(EastWestRedLamp, EastWestBase + FVector(0.0f, 0.0f, 58.0f), FVector(0.17f, 0.17f, 0.17f), RedColor, true);
    EastWestAmberLamp = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("EastWestAmberLamp"));
    ConfigurePart(EastWestAmberLamp, EastWestBase, FVector(0.17f, 0.17f, 0.17f), AmberColor, true);
    EastWestGreenLamp = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("EastWestGreenLamp"));
    ConfigurePart(EastWestGreenLamp, EastWestBase - FVector(0.0f, 0.0f, 58.0f), FVector(0.17f, 0.17f, 0.17f), GreenColor, true);

    NorthSouthRedLamp = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("NorthSouthRedLamp"));
    ConfigurePart(NorthSouthRedLamp, NorthSouthBase + FVector(0.0f, 0.0f, 58.0f), FVector(0.17f, 0.17f, 0.17f), RedColor, true);
    NorthSouthAmberLamp = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("NorthSouthAmberLamp"));
    ConfigurePart(NorthSouthAmberLamp, NorthSouthBase, FVector(0.17f, 0.17f, 0.17f), AmberColor, true);
    NorthSouthGreenLamp = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("NorthSouthGreenLamp"));
    ConfigurePart(NorthSouthGreenLamp, NorthSouthBase - FVector(0.0f, 0.0f, 58.0f), FVector(0.17f, 0.17f, 0.17f), GreenColor, true);
}

void ACityLifeIndiaTrafficSignal::BeginPlay()
{
    Super::BeginPlay();
    UpdateSignalVisuals();
}

void ACityLifeIndiaTrafficSignal::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);
    PhaseElapsed += DeltaSeconds;

    float PhaseDuration = AmberDuration;
    switch (CurrentPhase)
    {
    case ESignalPhase::EastWestGreen:
        PhaseDuration = EastWestGreenDuration;
        break;
    case ESignalPhase::EastWestAmber:
        PhaseDuration = AmberDuration;
        break;
    case ESignalPhase::NorthSouthGreen:
        PhaseDuration = NorthSouthGreenDuration;
        break;
    case ESignalPhase::NorthSouthAmber:
        PhaseDuration = AmberDuration;
        break;
    }

    if (PhaseElapsed >= PhaseDuration)
    {
        PhaseElapsed -= PhaseDuration;
        AdvancePhase();
        UpdateSignalVisuals();
    }
}

void ACityLifeIndiaTrafficSignal::AdvancePhase()
{
    switch (CurrentPhase)
    {
    case ESignalPhase::EastWestGreen:
        CurrentPhase = ESignalPhase::EastWestAmber;
        break;
    case ESignalPhase::EastWestAmber:
        CurrentPhase = ESignalPhase::NorthSouthGreen;
        break;
    case ESignalPhase::NorthSouthGreen:
        CurrentPhase = ESignalPhase::NorthSouthAmber;
        break;
    case ESignalPhase::NorthSouthAmber:
        CurrentPhase = ESignalPhase::EastWestGreen;
        break;
    }
}

void ACityLifeIndiaTrafficSignal::UpdateSignalVisuals()
{
    const bool bEastWestGreen = CurrentPhase == ESignalPhase::EastWestGreen;
    const bool bEastWestAmber = CurrentPhase == ESignalPhase::EastWestAmber;
    const bool bNorthSouthGreen = CurrentPhase == ESignalPhase::NorthSouthGreen;
    const bool bNorthSouthAmber = CurrentPhase == ESignalPhase::NorthSouthAmber;

    EastWestGreenLamp->SetVisibility(bEastWestGreen);
    EastWestAmberLamp->SetVisibility(bEastWestAmber);
    EastWestRedLamp->SetVisibility(!bEastWestGreen && !bEastWestAmber);

    NorthSouthGreenLamp->SetVisibility(bNorthSouthGreen);
    NorthSouthAmberLamp->SetVisibility(bNorthSouthAmber);
    NorthSouthRedLamp->SetVisibility(!bNorthSouthGreen && !bNorthSouthAmber);
}

bool ACityLifeIndiaTrafficSignal::IsEastWestGreen() const
{
    return CurrentPhase == ESignalPhase::EastWestGreen;
}

bool ACityLifeIndiaTrafficSignal::IsNorthSouthGreen() const
{
    return CurrentPhase == ESignalPhase::NorthSouthGreen;
}

bool ACityLifeIndiaTrafficSignal::CanPedestriansCrossEastWestRoad() const
{
    return CurrentPhase == ESignalPhase::NorthSouthGreen;
}

bool ACityLifeIndiaTrafficSignal::CanPedestriansCrossNorthSouthRoad() const
{
    return CurrentPhase == ESignalPhase::EastWestGreen;
}

FString ACityLifeIndiaTrafficSignal::GetPhaseDescription() const
{
    switch (CurrentPhase)
    {
    case ESignalPhase::EastWestGreen:
        return TEXT("East-West: GREEN");
    case ESignalPhase::EastWestAmber:
        return TEXT("East-West: AMBER");
    case ESignalPhase::NorthSouthGreen:
        return TEXT("North-South: GREEN");
    case ESignalPhase::NorthSouthAmber:
        return TEXT("North-South: AMBER");
    default:
        return TEXT("Signal: RED");
    }
}
