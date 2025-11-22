import Foundation
import CoreData
import CoreLocation

@objc(Event)
public class Event: NSManagedObject, Identifiable {
    @NSManaged public var id: UUID
    @NSManaged public var title: String
    @NSManaged public var eventDescription: String
    @NSManaged public var date: Date
    @NSManaged public var locationName: String
    @NSManaged public var latitude: Double
    @NSManaged public var longitude: Double
    @NSManaged public var category: String
    @NSManaged public var isFavorite: Bool
    @NSManaged public var imageName: String?
    @NSManaged public var videoURL: URL?
    
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

extension Event {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Event> {
        return NSFetchRequest<Event>(entityName: "Event")
    }
    
    @discardableResult
    static func create(
        in context: NSManagedObjectContext,
        id: UUID = UUID(),
        title: String,
        eventDescription: String,
        date: Date = Date(),
        locationName: String,
        latitude: Double,
        longitude: Double,
        category: String,
        isFavorite: Bool = false,
        imageName: String? = nil,
        videoURL: URL? = nil
    ) -> Event {
        let event = Event(context: context)
        event.id = id
        event.title = title
        event.eventDescription = eventDescription
        event.date = date
        event.locationName = locationName
        event.latitude = latitude
        event.longitude = longitude
        event.category = category
        event.isFavorite = isFavorite
        event.imageName = imageName
        event.videoURL = videoURL
        return event
    }
}

// MARK: - Preview Data
extension Event {
    static var preview: Event {
        let context = PersistenceController.preview.container.viewContext
        return Event.create(
            in: context,
            title: "Sample Event",
            eventDescription: "This is a sample event description.",
            date: Date().addingTimeInterval(86400), // Tomorrow
            locationName: "Sample Location",
            latitude: 37.3346,
            longitude: -122.0090,
            category: "Music",
            imageName: "sample-poster"
        )
    }
}
