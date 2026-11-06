# arene_api_client.model.CreateBattleDto

## Load the model package
```dart
import 'package:arene_api_client/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**creatorA** | **String** |  | 
**creatorB** | **String** |  | 
**jurors** | **List&lt;String&gt;** | Facultatif ; une liste vide est utilisée si la propriété est absente. | [optional] 
**specialEvent** | **bool** | À true uniquement pour un événement spécial avec jury, poids public/jury annoncé à 50/50. Une liste de jurés fournie sans ce champ déclare aussi un événement spécial. | [optional] 
**finalTierMinSupporters** | **num** |  | 
**scheduledAt** | [**DateTime**](DateTime.md) | Heure de début prévue, pour l’annonce et le rappel. | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


