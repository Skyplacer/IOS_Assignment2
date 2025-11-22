import CoreData
import Combine

class EventStore: ObservableObject {
    static let shared = EventStore()
    private let container: NSPersistentContainer
    private let context: NSManagedObjectContext
    
    @Published var allEvents: [Event] = []
    @Published var favoriteEvents: [Event] = []
    @Published var searchQuery: String = ""
    @Published var selectedCategory: String? = nil
    
    private var cancellables = Set<AnyCancellable>()
    
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "LocalEventFinderTV")
        
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        
        container.loadPersistentStores { description, error in
            if let error = error as NSError? {
                fatalError("Failed to load Core Data stack: \(error), \(error.userInfo)")
            }
        }
        
        context = container.viewContext
        context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        
        // Setup publishers for automatic updates
        setupPublishers()
        
        // Load sample data if needed
        if !inMemory && allEvents.isEmpty {
            loadSampleData()
        }
    }
    
    private func setupPublishers() {
        // Combine publishers for automatic updates
        $searchQuery
            .combineLatest($selectedCategory)
            .sink { [weak self] _ in
                self?.fetchEvents()
            }
            .store(in: &cancellables)
    }
    
    func fetchEvents() {
        let request = Event.fetchRequest()
        var predicates: [NSPredicate] = []
        
        // Add search predicate if query exists
        if !searchQuery.isEmpty {
            let searchPredicate = NSPredicate(
                format: "title CONTAINS[cd] %@ OR eventDescription CONTAINS[cd] %@",
                searchQuery, searchQuery
            )
            predicates.append(searchPredicate)
        }
        
        // Add category filter if selected
        if let category = selectedCategory, !category.isEmpty {
            predicates.append(NSPredicate(format: "category == %@", category))
        }
        
        // Combine predicates
        if !predicates.isEmpty {
            request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
        }
        
        // Sort by date
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Event.date, ascending: true)]
        
        do {
            allEvents = try context.fetch(request)
            favoriteEvents = allEvents.filter { $0.isFavorite }
        } catch {
            print("Failed to fetch events: \(error)")
            allEvents = []
            favoriteEvents = []
        }
    }
    
    func toggleFavorite(_ event: Event) {
        event.isFavorite.toggle()
        saveContext()
    }
    
    func saveContext() {
        guard context.hasChanges else { return }
        
        do {
            try context.save()
            fetchEvents() // Refresh the events
        } catch {
            let nsError = error as NSError
            print("Unresolved error \(nsError), \(nsError.userInfo)")
        }
    }
    
    // MARK: - Sample Data
    
    private func loadSampleData() {
        guard let url = Bundle.main.url(forResource: "events", withExtension: "json") else {
            print("Could not find events.json in bundle")
            return
        }
        
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.userInfo[.managedObjectContext] = context
            decoder.dateDecodingStrategy = .iso8601
            
            _ = try decoder.decode([Event].self, from: data)
            saveContext()
        } catch {
            print("Error loading sample data: \(error)")
        }
    }
    
    // MARK: - Preview Support
    
    static var preview: EventStore = {
        let store = EventStore(inMemory: true)
        
        // Add sample events for preview
        for _ in 0..<10 {
            _ = Event.preview
        }
        
        store.saveContext()
        return store
    }()
}

// MARK: - Core Data Stack

struct PersistenceController {
    static let shared = PersistenceController()
    
    let container: NSPersistentContainer
    
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "LocalEventFinderTV")
        
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        
        container.loadPersistentStores { description, error in
            if let error = error as NSError? {
                fatalError("Failed to load Core Data stack: \(error), \(error.userInfo)")
            }
        }
        
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
    
    // For SwiftUI previews
    static var preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext
        
        // Add sample events for preview
        for _ in 0..<10 {
            _ = Event.preview
        }
        
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        
        return result
    }()
}
