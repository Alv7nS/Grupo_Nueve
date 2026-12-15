# Diagrama de classes — app Flutter (versão beta)

Modelos (entidades) e camada de serviços (MVC: modelos ↔ serviços ↔ ecrãs).

```mermaid
classDiagram
  direction LR
  class AppUser {
    +int id
    +String name
    +String email
    +String role
    +int points
    +bool isManager
    +fromJson(json) AppUser
    +toJson() Map
  }
  class Donation {
    +int dbId
    +String id
    +String category
    +String condition
    +String fabric
    +String composition
    +String notes
    +DonationStatus status
    +String qrCode
    +List~String~ photos
    +fromJson(json) Donation
    +toCreateJson() Map
  }
  class DonationStatus {
    <<enumeration>>
    inReview
    approved
    rejected
    delivered
  }
  class Product {
    +String id
    +String name
    +String gender
    +String category
    +String size
    +double price
    +String lot
    +String image
    +fromJson(json) Product
  }
  class CollectionPoint {
    +int id
    +String name
    +String address
    +double lat
    +double lng
    +String distance
    +fromJson(json) CollectionPoint
    +withDistance(texto) CollectionPoint
  }
  class LocationService {
    <<geolocator>>
    +LatLng lastPosition
    +currentPosition() Future~LatLng~
    +sortByDistance(origem, pontos) List~CollectionPoint~
    +formatMeters(m) String
    +openDirections(ponto) Future~bool~
  }
  class ShippingResult {
    +String address
    +String postalCode
    +ShippingQuote quote
  }
  class PointsEntry {
    +String description
    +int amount
  }
  class ApiClient {
    +get(path) Future
    +post(path, body) Future
    +patch(path, body) Future
    +uploadImages(path, images) Future
    +String token
  }
  class AuthService {
    +login(email, password) Future~AppUser~
    +register(name, email, password) Future~AppUser~
    +restore() Future~AppUser~
    +refreshMe() Future~AppUser~
    +logout() Future
  }
  class DonationService {
    +fetchMine() Future~List~Donation~~
    +create(DonationDraft) Future~Donation~
    +fetchOne(donation) Future~Donation~
    +fetchForManager(estado) Future~List~Donation~~
    +setStatus(donation, status) Future~Donation~
    +lookupQr(codigo) Future~Donation~
    +validateDelivery(codigo) Future
    +choosePoint(donation, point) Future~Donation~
  }
  class PointsService {
    +fetchMine() Future
  }
  class SessionStore {
    <<shared_preferences>>
    +save(token, user) Future
    +load() Future
    +clear() Future
    +saveServer(url) Future
  }
  class DonationDraft {
    +Donation donation
    +List~DraftPhoto~ photos
  }
  class DraftPhoto {
    +Uint8List bytes
    +String asset
    +String filename
    +bool isReal
  }
  class CatalogService {
    +fetchProducts() Future~List~Product~~
    +fetchCollectionPoints() Future~List~CollectionPoint~~
  }
  class MockData {
    <<cache>>
    +AppUser currentUser
    +List~Donation~ donations
    +List~Product~ products
    +List~Product~ cart
  }

  AppUser "1" --> "0..*" Donation : submete
  AppUser "1" --> "0..*" PointsEntry : acumula
  Donation --> DonationStatus
  Donation "0..*" --> "0..1" CollectionPoint : entregue em
  Donation "0..*" --> "0..1" ShippingResult : envio por correio
  Product "0..*" ..> Donation : feita com tecido de
  AuthService ..> ApiClient
  DonationService ..> ApiClient
  CatalogService ..> ApiClient
  AuthService ..> MockData : atualiza
  DonationService ..> MockData : atualiza
  CatalogService ..> MockData : atualiza
  PointsService ..> ApiClient
  AuthService ..> SessionStore : guarda sessão
  DonationDraft --> Donation
  DonationDraft "1" --> "1..4" DraftPhoto : fotografias
  DonationService ..> DonationDraft : envia
  LocationService ..> CollectionPoint : ordena por distância
```

Imagem: [diagrama_classes.png](diagrama_classes.png)
