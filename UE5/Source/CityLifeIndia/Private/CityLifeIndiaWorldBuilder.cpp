#include "CityLifeIndiaWorldBuilder.h"
#include "CityLifeIndiaVehicle.h"
#include "CityLifeIndiaPedestrian.h"
#include "CityLifeIndiaTrafficCar.h"
#include "CityLifeIndiaMissionDirector.h"
#include "CityLifeIndiaTrafficSignal.h"
#include "CityLifeIndiaInteractionPoint.h"
#include "CityLifeIndiaHazardZone.h"
#include "Components/SceneComponent.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/StaticMesh.h"
#include "Engine/World.h"
#include "Engine/DirectionalLight.h"
#include "Components/DirectionalLightComponent.h"
#include "Engine/SkyLight.h"
#include "Components/SkyLightComponent.h"
#include "Engine/ExponentialHeightFog.h"
#include "Components/ExponentialHeightFogComponent.h"
#include "Materials/MaterialInterface.h"
#include "Materials/MaterialInstanceDynamic.h"
#include "UObject/ConstructorHelpers.h"

ACityLifeIndiaWorldBuilder::ACityLifeIndiaWorldBuilder()
{
    PrimaryActorTick.bCanEverTick = false;
    USceneComponent* SceneRoot = CreateDefaultSubobject<USceneComponent>(TEXT("SceneRoot"));
    SetRootComponent(SceneRoot);
    SceneRoot->SetMobility(EComponentMobility::Static);

    static ConstructorHelpers::FObjectFinder<UStaticMesh> CubeFinder(TEXT("/Engine/BasicShapes/Cube.Cube"));
    if (CubeFinder.Succeeded()) { CubeMesh = CubeFinder.Object; }

    static ConstructorHelpers::FObjectFinder<UMaterialInterface> MaterialFinder(TEXT("/Engine/BasicShapes/BasicShapeMaterial"));
    if (MaterialFinder.Succeeded()) { BaseMaterial = MaterialFinder.Object; }
}

void ACityLifeIndiaWorldBuilder::BeginPlay()
{
    Super::BeginPlay();
    BuildCoastalTown();
}

UStaticMeshComponent* ACityLifeIndiaWorldBuilder::AddBox(const TCHAR* Name, const FVector& Location, const FVector& Dimensions, const FLinearColor& Color, bool bBlocksPlayer)
{
    if (!CubeMesh) { return nullptr; }

    UStaticMeshComponent* Box = NewObject<UStaticMeshComponent>(this, MakeUniqueObjectName(this, UStaticMeshComponent::StaticClass(), FName(Name)));
    if (!Box) { return nullptr; }

    AddInstanceComponent(Box);
    Box->SetupAttachment(RootComponent);
    Box->SetStaticMesh(CubeMesh);
    Box->SetRelativeLocation(Location);
    Box->SetRelativeScale3D(Dimensions / 100.0f);
    Box->SetMobility(EComponentMobility::Static);
    Box->SetCollisionEnabled(bBlocksPlayer ? ECollisionEnabled::QueryAndPhysics : ECollisionEnabled::NoCollision);
    Box->SetCollisionProfileName(bBlocksPlayer ? TEXT("BlockAll") : TEXT("NoCollision"));

    if (BaseMaterial)
    {
        UMaterialInstanceDynamic* DynamicMaterial = UMaterialInstanceDynamic::Create(BaseMaterial, this);
        if (DynamicMaterial)
        {
            DynamicMaterial->SetVectorParameterValue(TEXT("Color"), Color);
            DynamicMaterial->SetVectorParameterValue(TEXT("BaseColor"), Color);
            Box->SetMaterial(0, DynamicMaterial);
        }
    }
    Box->RegisterComponent();
    return Box;
}

void ACityLifeIndiaWorldBuilder::AddBuilding(const TCHAR* Name, const FVector& Location, float Width, float Depth, float Height, const FLinearColor& FacadeColor)
{
    AddBox(Name, Location + FVector(0.0f, 0.0f, Height * 0.5f), FVector(Width, Depth, Height), FacadeColor);
    AddBox(TEXT("FlatRoof"), Location + FVector(0.0f, 0.0f, Height + 12.0f), FVector(Width + 24.0f, Depth + 24.0f, 24.0f), FLinearColor(0.22f, 0.23f, 0.22f));
    AddBox(TEXT("FrontVeranda"), Location + FVector(Width * 0.5f + 24.0f, 0.0f, 145.0f), FVector(48.0f, Depth * 0.76f, 18.0f), FLinearColor(0.72f, 0.65f, 0.48f));

    // Repeated window frames and dark glass give each block a clearer building façade.
    const int32 FloorCount = FMath::Clamp(FMath::FloorToInt(Height / 250.0f), 1, 3);
    for (int32 FloorIndex = 0; FloorIndex < FloorCount; ++FloorIndex)
    {
        const float WindowZ = 175.0f + FloorIndex * 220.0f;
        for (int32 Side = -1; Side <= 1; Side += 2)
        {
            const float WindowY = Side * Depth * 0.24f;
            AddBox(TEXT("FacadeWindowFrame"), Location + FVector(Width * 0.5f + 8.0f, WindowY, WindowZ), FVector(18.0f, 98.0f, 126.0f), FLinearColor(0.88f, 0.81f, 0.66f), false);
            AddBox(TEXT("FacadeWindowGlass"), Location + FVector(Width * 0.5f + 18.0f, WindowY, WindowZ), FVector(7.0f, 76.0f, 100.0f), FLinearColor(0.07f, 0.20f, 0.25f), false);
            AddBox(TEXT("FacadeWindowMullion"), Location + FVector(Width * 0.5f + 23.0f, WindowY, WindowZ), FVector(5.0f, 7.0f, 100.0f), FLinearColor(0.78f, 0.73f, 0.62f), false);
        }
    }

    AddBox(TEXT("BuildingEntranceDoor"), Location + FVector(Width * 0.5f + 9.0f, 0.0f, 88.0f), FVector(18.0f, 86.0f, 176.0f), FLinearColor(0.20f, 0.13f, 0.08f), false);
    AddBox(TEXT("RoofWaterTank"), Location + FVector(-Width * 0.22f, Depth * 0.20f, Height + 92.0f), FVector(150.0f, 150.0f, 160.0f), FLinearColor(0.35f, 0.40f, 0.42f), false);
}

void ACityLifeIndiaWorldBuilder::BuildOutdoorLighting(UWorld* World)
{
    if (!World)
    {
        return;
    }

    FActorSpawnParameters LightingSpawnParameters;
    LightingSpawnParameters.SpawnCollisionHandlingOverride = ESpawnActorCollisionHandlingMethod::AlwaysSpawn;

    ADirectionalLight* SunLight = World->SpawnActor<ADirectionalLight>(
        ADirectionalLight::StaticClass(), FVector(0.0f, 0.0f, 1000.0f),
        FRotator(-38.0f, -28.0f, 0.0f), LightingSpawnParameters);
    if (SunLight && SunLight->GetLightComponent())
    {
        SunLight->GetLightComponent()->SetMobility(EComponentMobility::Movable);
        SunLight->GetLightComponent()->SetIntensity(65000.0f);
        SunLight->GetLightComponent()->SetLightColor(FLinearColor(1.0f, 0.88f, 0.72f));
        SunLight->GetLightComponent()->SetCastShadows(true);
    }

    ASkyLight* AmbientSky = World->SpawnActor<ASkyLight>(
        ASkyLight::StaticClass(), FVector::ZeroVector, FRotator::ZeroRotator, LightingSpawnParameters);
    if (AmbientSky && AmbientSky->GetLightComponent())
    {
        AmbientSky->GetLightComponent()->SetMobility(EComponentMobility::Movable);
        AmbientSky->GetLightComponent()->SetIntensity(0.85f);
        AmbientSky->GetLightComponent()->RecaptureSky();
    }

    AExponentialHeightFog* CoastalHaze = World->SpawnActor<AExponentialHeightFog>(
        AExponentialHeightFog::StaticClass(), FVector(0.0f, 0.0f, 0.0f),
        FRotator::ZeroRotator, LightingSpawnParameters);
    if (CoastalHaze && CoastalHaze->GetComponent())
    {
        CoastalHaze->GetComponent()->SetFogDensity(0.008f);
        CoastalHaze->GetComponent()->SetFogHeightFalloff(0.22f);
        CoastalHaze->GetComponent()->SetFogInscatteringColor(FLinearColor(0.55f, 0.68f, 0.73f));
        CoastalHaze->GetComponent()->SetStartDistance(1200.0f);
    }
}

void ACityLifeIndiaWorldBuilder::AddMarketStall(const TCHAR* Name, const FVector& Location, const FLinearColor& AwningColor)
{
    AddBox(Name, Location + FVector(0.0f, 0.0f, 52.0f), FVector(190.0f, 150.0f, 104.0f), FLinearColor(0.55f, 0.32f, 0.17f));
    AddBox(TEXT("MarketAwning"), Location + FVector(0.0f, 0.0f, 132.0f), FVector(230.0f, 190.0f, 22.0f), AwningColor);
    AddBox(TEXT("MarketCounter"), Location + FVector(0.0f, -82.0f, 72.0f), FVector(205.0f, 22.0f, 12.0f), FLinearColor(0.82f, 0.72f, 0.52f));
}

void ACityLifeIndiaWorldBuilder::BuildCoastalTown()
{
    AddBox(TEXT("TownGround"), FVector(0.0f, 0.0f, -28.0f), FVector(6000.0f, 6000.0f, 40.0f), FLinearColor(0.20f, 0.31f, 0.23f));
    AddBox(TEXT("MainRoadEastWest"), FVector(0.0f, 0.0f, -3.0f), FVector(6000.0f, 760.0f, 14.0f), FLinearColor(0.105f, 0.115f, 0.12f));
    AddBox(TEXT("MainRoadNorthSouth"), FVector(0.0f, 0.0f, 0.0f), FVector(760.0f, 6000.0f, 14.0f), FLinearColor(0.105f, 0.115f, 0.12f));

    // Raised pavement edges and a few roadside trees break up the long road corridors.
    AddBox(TEXT("EastWestNorthKerb"), FVector(0.0f, 405.0f, 8.0f), FVector(6000.0f, 28.0f, 18.0f), FLinearColor(0.58f, 0.56f, 0.49f));
    AddBox(TEXT("EastWestSouthKerb"), FVector(0.0f, -405.0f, 8.0f), FVector(6000.0f, 28.0f, 18.0f), FLinearColor(0.58f, 0.56f, 0.49f));
    AddBox(TEXT("NorthSouthEastKerb"), FVector(405.0f, 0.0f, 8.0f), FVector(28.0f, 6000.0f, 18.0f), FLinearColor(0.58f, 0.56f, 0.49f));
    AddBox(TEXT("NorthSouthWestKerb"), FVector(-405.0f, 0.0f, 8.0f), FVector(28.0f, 6000.0f, 18.0f), FLinearColor(0.58f, 0.56f, 0.49f));

    for (int32 TreeIndex = 0; TreeIndex < 5; ++TreeIndex)
    {
        const float TreeX = -2300.0f + TreeIndex * 1150.0f;
        AddBox(TEXT("RoadsideTreeTrunkNorth"), FVector(TreeX, 760.0f, 125.0f), FVector(34.0f, 34.0f, 250.0f), FLinearColor(0.31f, 0.19f, 0.10f));
        AddBox(TEXT("RoadsideTreeCanopyNorth"), FVector(TreeX, 760.0f, 285.0f), FVector(210.0f, 190.0f, 110.0f), FLinearColor(0.12f, 0.31f, 0.14f), false);
        AddBox(TEXT("RoadsideTreeTrunkSouth"), FVector(TreeX, -760.0f, 125.0f), FVector(34.0f, 34.0f, 250.0f), FLinearColor(0.31f, 0.19f, 0.10f));
        AddBox(TEXT("RoadsideTreeCanopySouth"), FVector(TreeX, -760.0f, 285.0f), FVector(210.0f, 190.0f, 110.0f), FLinearColor(0.12f, 0.31f, 0.14f), false);
    }

    for (int32 Offset = -2500; Offset <= 2500; Offset += 320)
    {
        AddBox(TEXT("RoadDashEW"), FVector(static_cast<float>(Offset), 0.0f, 5.5f), FVector(150.0f, 12.0f, 2.0f), FLinearColor(0.88f, 0.82f, 0.58f), false);
        AddBox(TEXT("RoadDashNS"), FVector(0.0f, static_cast<float>(Offset), 5.5f), FVector(12.0f, 150.0f, 2.0f), FLinearColor(0.88f, 0.82f, 0.58f), false);
    }

    // Zebra crossings at the four approaches to the central junction.
    for (int32 Stripe = 0; Stripe < 7; ++Stripe)
    {
        const float Offset = -300.0f + Stripe * 100.0f;
        AddBox(TEXT("CrosswalkWest"), FVector(-480.0f, Offset, 7.2f), FVector(18.0f, 58.0f, 2.0f), FLinearColor(0.88f, 0.88f, 0.82f), false);
        AddBox(TEXT("CrosswalkEast"), FVector(480.0f, Offset, 7.2f), FVector(18.0f, 58.0f, 2.0f), FLinearColor(0.88f, 0.88f, 0.82f), false);
        AddBox(TEXT("CrosswalkSouth"), FVector(Offset, -480.0f, 7.2f), FVector(58.0f, 18.0f, 2.0f), FLinearColor(0.88f, 0.88f, 0.82f), false);
        AddBox(TEXT("CrosswalkNorth"), FVector(Offset, 480.0f, 7.2f), FVector(58.0f, 18.0f, 2.0f), FLinearColor(0.88f, 0.88f, 0.82f), false);
    }

    AddBuilding(TEXT("HarbourOffice"), FVector(-1320.0f, 1260.0f, 0.0f), 520.0f, 390.0f, 620.0f, FLinearColor(0.76f, 0.68f, 0.52f));
    AddBuilding(TEXT("CoastalHouseA"), FVector(1320.0f, 1260.0f, 0.0f), 440.0f, 360.0f, 340.0f, FLinearColor(0.82f, 0.69f, 0.50f));
    AddBuilding(TEXT("CoastalHouseB"), FVector(-1320.0f, -1260.0f, 0.0f), 460.0f, 380.0f, 390.0f, FLinearColor(0.72f, 0.74f, 0.61f));
    AddBuilding(TEXT("BusStandBlock"), FVector(1320.0f, -1260.0f, 0.0f), 540.0f, 410.0f, 480.0f, FLinearColor(0.67f, 0.72f, 0.75f));
    AddBuilding(TEXT("CourierDispatchDepot"), FVector(1740.0f, -850.0f, 0.0f), 400.0f, 320.0f, 320.0f, FLinearColor(0.62f, 0.66f, 0.68f));
    AddBuilding(TEXT("CoastalCommunityClinic"), FVector(2470.0f, -1510.0f, 0.0f), 440.0f, 360.0f, 350.0f, FLinearColor(0.82f, 0.83f, 0.76f));
    AddBox(TEXT("ClinicRedCrossSignBoard"), FVector(2700.0f, -1510.0f, 300.0f), FVector(180.0f, 22.0f, 90.0f), FLinearColor(0.90f, 0.16f, 0.16f), false);
    AddBox(TEXT("ClinicRedCrossVertical"), FVector(2700.0f, -1510.0f, 300.0f), FVector(22.0f, 28.0f, 70.0f), FLinearColor(0.98f, 0.98f, 0.94f), false);
    AddBuilding(TEXT("MarketShopOne"), FVector(-2100.0f, 300.0f, 0.0f), 300.0f, 250.0f, 300.0f, FLinearColor(0.75f, 0.48f, 0.27f));
    AddBuilding(TEXT("MarketShopTwo"), FVector(-2100.0f, -350.0f, 0.0f), 300.0f, 250.0f, 270.0f, FLinearColor(0.78f, 0.72f, 0.51f));
    AddMarketStall(TEXT("FishMarketStall"), FVector(-1720.0f, 520.0f, 0.0f), FLinearColor(0.78f, 0.22f, 0.16f));
    AddMarketStall(TEXT("TeaShopStall"), FVector(-1720.0f, -120.0f, 0.0f), FLinearColor(0.16f, 0.42f, 0.27f));

    // A small open-front tea shop: low floor, four collision walls, counter and shelves.
    AddBox(TEXT("TeaShopInteriorFloor"), FVector(2100.0f, 1350.0f, -2.0f), FVector(620.0f, 480.0f, 16.0f), FLinearColor(0.62f, 0.52f, 0.39f));
    AddBox(TEXT("TeaShopLeftWall"), FVector(1780.0f, 1350.0f, 155.0f), FVector(36.0f, 480.0f, 310.0f), FLinearColor(0.78f, 0.65f, 0.46f));
    AddBox(TEXT("TeaShopRightWall"), FVector(2420.0f, 1350.0f, 155.0f), FVector(36.0f, 480.0f, 310.0f), FLinearColor(0.78f, 0.65f, 0.46f));
    AddBox(TEXT("TeaShopRearWall"), FVector(2100.0f, 1590.0f, 155.0f), FVector(676.0f, 36.0f, 310.0f), FLinearColor(0.78f, 0.65f, 0.46f));
    AddBox(TEXT("TeaShopFrontLeftWall"), FVector(1900.0f, 1110.0f, 155.0f), FVector(236.0f, 36.0f, 310.0f), FLinearColor(0.78f, 0.65f, 0.46f));
    AddBox(TEXT("TeaShopFrontRightWall"), FVector(2300.0f, 1110.0f, 155.0f), FVector(236.0f, 36.0f, 310.0f), FLinearColor(0.78f, 0.65f, 0.46f));
    AddBox(TEXT("TeaShopServingCounter"), FVector(2250.0f, 1490.0f, 55.0f), FVector(235.0f, 70.0f, 110.0f), FLinearColor(0.34f, 0.20f, 0.12f));
    AddBox(TEXT("TeaShopShelf"), FVector(1855.0f, 1460.0f, 120.0f), FVector(60.0f, 230.0f, 240.0f), FLinearColor(0.42f, 0.28f, 0.16f));
    AddBox(TEXT("TeaShopSignBoard"), FVector(2100.0f, 1068.0f, 300.0f), FVector(220.0f, 22.0f, 92.0f), FLinearColor(0.12f, 0.38f, 0.22f), false);

    // Additional streetside lighting props and a small harbour fishing boat silhouette.
    for (int32 LampIndex = 0; LampIndex < 4; ++LampIndex)
    {
        const float LampX = -2100.0f + LampIndex * 1400.0f;
        AddBox(TEXT("PromenadeLampPole"), FVector(LampX, 2180.0f, 190.0f), FVector(18.0f, 18.0f, 380.0f), FLinearColor(0.18f, 0.19f, 0.20f));
        AddBox(TEXT("PromenadeLampHead"), FVector(LampX, 2180.0f, 390.0f), FVector(120.0f, 72.0f, 28.0f), FLinearColor(0.95f, 0.77f, 0.38f), false);
    }
    AddBox(TEXT("HarbourFishingBoatHull"), FVector(2050.0f, 2760.0f, 55.0f), FVector(460.0f, 125.0f, 72.0f), FLinearColor(0.22f, 0.26f, 0.28f), false);
    AddBox(TEXT("HarbourFishingBoatCabin"), FVector(1940.0f, 2760.0f, 132.0f), FVector(135.0f, 104.0f, 108.0f), FLinearColor(0.84f, 0.75f, 0.56f), false);

    AddBox(TEXT("SeaWater"), FVector(0.0f, 2780.0f, -12.0f), FVector(6000.0f, 440.0f, 8.0f), FLinearColor(0.055f, 0.30f, 0.39f), false);
    AddBox(TEXT("HarbourPromenade"), FVector(0.0f, 2510.0f, 4.0f), FVector(6000.0f, 120.0f, 18.0f), FLinearColor(0.72f, 0.66f, 0.53f));
    AddBox(TEXT("OldPierDeck"), FVector(-720.0f, 2220.0f, 24.0f), FVector(520.0f, 760.0f, 32.0f), FLinearColor(0.38f, 0.25f, 0.15f));
    for (int32 PierX = -940; PierX <= -500; PierX += 220)
    {
        AddBox(TEXT("PierPost"), FVector(static_cast<float>(PierX), 2220.0f, -65.0f), FVector(34.0f, 34.0f, 190.0f), FLinearColor(0.27f, 0.18f, 0.12f));
    }

    for (int32 Index = 0; Index < 8; ++Index)
    {
        const float X = -2500.0f + Index * 700.0f;
        AddBox(TEXT("PromenadePalmTrunk"), FVector(X, 2420.0f, 180.0f), FVector(28.0f, 28.0f, 360.0f), FLinearColor(0.34f, 0.22f, 0.12f));
        AddBox(TEXT("PromenadePalmCrown"), FVector(X, 2420.0f, 375.0f), FVector(210.0f, 160.0f, 42.0f), FLinearColor(0.12f, 0.34f, 0.16f), false);
        AddBox(TEXT("PromenadeBench"), FVector(X + 150.0f, 2350.0f, 34.0f), FVector(120.0f, 34.0f, 12.0f), FLinearColor(0.32f, 0.19f, 0.10f));
    }

    AddBox(TEXT("BusStopSignPost"), FVector(560.0f, -520.0f, 145.0f), FVector(12.0f, 12.0f, 290.0f), FLinearColor(0.16f, 0.18f, 0.19f));
    AddBox(TEXT("BusStopSignBoard"), FVector(560.0f, -520.0f, 300.0f), FVector(140.0f, 18.0f, 72.0f), FLinearColor(0.86f, 0.69f, 0.12f), false);

    if (UWorld* World = GetWorld())
    {
        BuildOutdoorLighting(World);
        FActorSpawnParameters SpawnParameters;
        SpawnParameters.SpawnCollisionHandlingOverride = ESpawnActorCollisionHandlingMethod::AlwaysSpawn;
        ACityLifeIndiaTrafficSignal* CityTrafficSignal = World->SpawnActor<ACityLifeIndiaTrafficSignal>(ACityLifeIndiaTrafficSignal::StaticClass(), FVector(430.0f, 430.0f, 0.0f), FRotator::ZeroRotator, SpawnParameters);
        // Mark a shallow-water section of the harbour edge as a slow-damage hazard.
        World->SpawnActor<ACityLifeIndiaHazardZone>(
            ACityLifeIndiaHazardZone::StaticClass(),
            FVector(2550.0f, 2575.0f, 0.0f),
            FRotator::ZeroRotator,
            SpawnParameters);
        World->SpawnActor<ACityLifeIndiaVehicle>(ACityLifeIndiaVehicle::StaticClass(), FVector(0.0f, -420.0f, 50.0f), FRotator(0.0f, 90.0f, 0.0f), SpawnParameters);

        auto SpawnPedestrian = [World, &SpawnParameters](const TArray<FVector>& Route, const FLinearColor& ShirtColor, float WalkSpeed)
        {
            if (ACityLifeIndiaPedestrian* Walker = World->SpawnActor<ACityLifeIndiaPedestrian>(ACityLifeIndiaPedestrian::StaticClass(), Route.Num() > 0 ? Route[0] : FVector::ZeroVector, FRotator::ZeroRotator, SpawnParameters))
            {
                Walker->SetRoute(Route, ShirtColor, WalkSpeed);
            }
        };

        auto SpawnInteractionPoint = [World, &SpawnParameters](
            const FVector& Location,
            const FString& DisplayName,
            ECityLifeInteractionType InteractionType,
            const FLinearColor& MarkerColor,
            const FString& PurchaseItemName,
            int32 ItemPrice,
            int32 HealthRestore)
        {
            if (ACityLifeIndiaInteractionPoint* Point = World->SpawnActor<ACityLifeIndiaInteractionPoint>(
                ACityLifeIndiaInteractionPoint::StaticClass(), Location, FRotator::ZeroRotator, SpawnParameters))
            {
                Point->ConfigureInteraction(DisplayName, InteractionType, MarkerColor, PurchaseItemName, ItemPrice, HealthRestore);
            }
        };

        SpawnInteractionPoint(FVector(2100.0f, 1060.0f, 0.0f), TEXT("Tea Shop"), ECityLifeInteractionType::ShopCounter, FLinearColor(0.12f, 0.86f, 0.46f), TEXT("Tea and snacks"), 25, 25);
        SpawnInteractionPoint(FVector(-1720.0f, 390.0f, 0.0f), TEXT("Fish Market"), ECityLifeInteractionType::ShopCounter, FLinearColor(0.94f, 0.45f, 0.12f), TEXT("Fish meal"), 60, 50);
        SpawnInteractionPoint(FVector(1500.0f, 620.0f, 0.0f), TEXT("Local Resident"), ECityLifeInteractionType::FriendlyNpc, FLinearColor(0.12f, 0.62f, 0.94f), FString(), 0, 0);
        SpawnInteractionPoint(FVector(560.0f, -650.0f, 0.0f), TEXT("Bus Stop Notice"), ECityLifeInteractionType::NoticeBoard, FLinearColor(0.94f, 0.78f, 0.16f), FString(), 0, 0);

        auto SpawnCrosswalkPedestrian = [World, &SpawnParameters, CityTrafficSignal](const TArray<FVector>& Route, const FLinearColor& ShirtColor, float WalkSpeed, bool bCrossesEastWestRoad)
        {
            if (ACityLifeIndiaPedestrian* Walker = World->SpawnActor<ACityLifeIndiaPedestrian>(ACityLifeIndiaPedestrian::StaticClass(), Route.Num() > 0 ? Route[0] : FVector::ZeroVector, FRotator::ZeroRotator, SpawnParameters))
            {
                Walker->SetCrosswalkRoute(Route, ShirtColor, WalkSpeed, CityTrafficSignal, bCrossesEastWestRoad);
            }
        };

        SpawnPedestrian({FVector(-2450.0f, 720.0f, 0.0f), FVector(-1500.0f, 720.0f, 0.0f), FVector(-1500.0f, 980.0f, 0.0f), FVector(-2450.0f, 980.0f, 0.0f)}, FLinearColor(0.12f, 0.30f, 0.58f), 118.0f);
        SpawnPedestrian({FVector(-480.0f, -520.0f, 0.0f), FVector(480.0f, -520.0f, 0.0f), FVector(480.0f, -610.0f, 0.0f), FVector(-480.0f, -610.0f, 0.0f)}, FLinearColor(0.63f, 0.22f, 0.12f), 102.0f);
        SpawnPedestrian({FVector(620.0f, 620.0f, 0.0f), FVector(1420.0f, 620.0f, 0.0f), FVector(1420.0f, 760.0f, 0.0f), FVector(620.0f, 760.0f, 0.0f)}, FLinearColor(0.16f, 0.43f, 0.27f), 124.0f);
        SpawnPedestrian({FVector(-2450.0f, 2300.0f, 0.0f), FVector(-1500.0f, 2300.0f, 0.0f), FVector(-1500.0f, 2380.0f, 0.0f), FVector(-2450.0f, 2380.0f, 0.0f)}, FLinearColor(0.62f, 0.45f, 0.12f), 108.0f);
        SpawnPedestrian({FVector(900.0f, 2320.0f, 0.0f), FVector(1800.0f, 2320.0f, 0.0f), FVector(1800.0f, 2400.0f, 0.0f), FVector(900.0f, 2400.0f, 0.0f)}, FLinearColor(0.34f, 0.18f, 0.48f), 115.0f);
        SpawnPedestrian({FVector(1850.0f, -700.0f, 0.0f), FVector(2500.0f, -700.0f, 0.0f), FVector(2500.0f, -560.0f, 0.0f), FVector(1850.0f, -560.0f, 0.0f)}, FLinearColor(0.70f, 0.66f, 0.54f), 110.0f);

        SpawnPedestrian({FVector(-2050.0f, 760.0f, 0.0f), FVector(-1480.0f, 760.0f, 0.0f), FVector(-1480.0f, 940.0f, 0.0f), FVector(-2050.0f, 940.0f, 0.0f)}, FLinearColor(0.16f, 0.43f, 0.31f), 116.0f);
        SpawnPedestrian({FVector(1850.0f, 880.0f, 0.0f), FVector(2380.0f, 880.0f, 0.0f), FVector(2380.0f, 1030.0f, 0.0f), FVector(1850.0f, 1030.0f, 0.0f)}, FLinearColor(0.56f, 0.28f, 0.16f), 108.0f);

        auto SpawnTrafficVehicle = [World, &SpawnParameters](const TArray<FVector>& Route, const FLinearColor& PaintColor, float CruiseSpeed, ECityLifeTrafficVehicleStyle VehicleStyle)
        {
            if (ACityLifeIndiaTrafficCar* TrafficVehicle = World->SpawnActor<ACityLifeIndiaTrafficCar>(ACityLifeIndiaTrafficCar::StaticClass(), Route.Num() > 0 ? Route[0] : FVector::ZeroVector, FRotator::ZeroRotator, SpawnParameters))
            {
                TrafficVehicle->SetRoute(Route, PaintColor, CruiseSpeed, VehicleStyle);
            }
        };

        SpawnTrafficVehicle({FVector(-2550.0f, -235.0f, 0.0f), FVector(2550.0f, -235.0f, 0.0f), FVector(2550.0f, -80.0f, 0.0f), FVector(-2550.0f, -80.0f, 0.0f)}, FLinearColor(0.78f, 0.58f, 0.08f), 390.0f, ECityLifeTrafficVehicleStyle::Car);
        SpawnTrafficVehicle({FVector(2550.0f, 235.0f, 0.0f), FVector(-2550.0f, 235.0f, 0.0f), FVector(-2550.0f, 80.0f, 0.0f), FVector(2550.0f, 80.0f, 0.0f)}, FLinearColor(0.12f, 0.48f, 0.68f), 300.0f, ECityLifeTrafficVehicleStyle::AutoRickshaw);
        SpawnTrafficVehicle({FVector(235.0f, -2550.0f, 0.0f), FVector(235.0f, 2550.0f, 0.0f), FVector(80.0f, 2550.0f, 0.0f), FVector(80.0f, -2550.0f, 0.0f)}, FLinearColor(0.62f, 0.16f, 0.12f), 260.0f, ECityLifeTrafficVehicleStyle::CityBus);

        // A slower local rickshaw creates a simple same-lane following/queue test.
        SpawnTrafficVehicle({FVector(-1900.0f, -235.0f, 0.0f), FVector(2550.0f, -235.0f, 0.0f), FVector(2550.0f, -80.0f, 0.0f), FVector(-1900.0f, -80.0f, 0.0f)}, FLinearColor(0.12f, 0.48f, 0.18f), 225.0f, ECityLifeTrafficVehicleStyle::AutoRickshaw);

        // Crosswalk pedestrians only move when the matching traffic stream has a full green phase.
        SpawnCrosswalkPedestrian({FVector(480.0f, -520.0f, 0.0f), FVector(480.0f, 520.0f, 0.0f)}, FLinearColor(0.10f, 0.30f, 0.60f), 150.0f, true);
        SpawnCrosswalkPedestrian({FVector(-520.0f, 480.0f, 0.0f), FVector(520.0f, 480.0f, 0.0f)}, FLinearColor(0.58f, 0.18f, 0.12f), 150.0f, false);

        World->SpawnActor<ACityLifeIndiaMissionDirector>(ACityLifeIndiaMissionDirector::StaticClass(), FVector::ZeroVector, FRotator::ZeroRotator, SpawnParameters);
    }
}
