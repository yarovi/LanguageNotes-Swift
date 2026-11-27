//
//  VocabularyStore.swift
//  LanguageNotes
//
//  Created by Yasmani Rosado on 27/11/26.
//

import Foundation
import Observation

@MainActor @Observable
final class VocabularyStore {
    private(set) var notes: [LanguageNote] = []
    private(set) var pagination: Pagination?
    private(set) var isLoading = false
    private(set) var isLoadingMore = false
    private(set) var isMutating = false
    private(set) var errorMessage: String?
    private(set) var hasLoaded = false
    @ObservationIgnored private let service: any LanguageNotesService
    @ObservationIgnored private let pageSize: Int

    init(service: any LanguageNotesService, pageSize: Int = 20) {
        self.service = service
        self.pageSize = max(1, pageSize)
    }

    var isBusy: Bool { isLoading || isLoadingMore || isMutating }
    var hasNextPage: Bool { pagination?.hasNextPage ?? false }
    var totalItems: Int { pagination?.totalItems ?? notes.count }
    var isEmpty: Bool { hasLoaded && notes.isEmpty && !isBusy && errorMessage == nil }

    func loadIfNeeded() async {
        guard !hasLoaded else { return }
        await refresh()
    }

    func refresh() async {
        guard !isBusy else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do { try await reload(pageCount: max(1, pagination?.page ?? 1)) }
        catch is CancellationError { }
        catch { errorMessage = error.localizedDescription }
    }

    func loadMore() async {
        guard !isBusy, let pagination, pagination.hasNextPage else { return }
        isLoadingMore = true
        errorMessage = nil
        defer { isLoadingMore = false }
        do {
            let result = try await fetch(page: pagination.page + 1)
            try Task.checkCancellation()
            notes = unique(notes + result.data)
            self.pagination = result.pagination
        } catch is CancellationError { }
        catch { errorMessage = error.localizedDescription }
    }

    func save(_ input: LanguageNoteInput) async -> Bool {
        await mutate {
            let note = try await self.service.save(input)
            self.notes = self.unique([note] + self.notes)
        }
    }

    func update(id: String, input: LanguageNoteInput) async -> Bool {
        await mutate {
            let note = try await self.service.update(id: id, input: input)
            if let index = self.notes.firstIndex(where: { $0.id == id }) {
                self.notes[index] = note
            }
        }
    }

    func delete(id: String) async -> Bool {
        await mutate {
            try await self.service.delete(id: id)
            self.notes.removeAll { $0.id == id }
        }
    }

    func clearError() { errorMessage = nil }

    private func mutate(_ operation: () async throws -> Void) async -> Bool {
        guard !isBusy else { return false }
        isMutating = true
        errorMessage = nil
        defer { isMutating = false }
        do { try await operation() }
        catch is CancellationError { return false }
        catch { errorMessage = error.localizedDescription; return false }
        // The mutation succeeded. Invalidate offsets before reconciling with server.
        let pageCount = max(1, pagination?.page ?? 1)
        pagination = nil
        hasLoaded = false
        do { try await reload(pageCount: pageCount) }
        catch { errorMessage = "Cambio guardado. Actualiza el listado para sincronizar los datos." }
        return true
    }

    private func fetch(page: Int) async throws -> LanguageNotesPage {
        let result = try await service.list(page: page, pageSize: pageSize)
        guard result.success, result.pagination.page == page,
              result.pagination.pageSize == pageSize,
              result.pagination.totalPages >= 0, result.pagination.totalItems >= 0 else {
            throw LanguageNotesError.invalidPagination
        }
        return result
    }

    private func reload(pageCount: Int) async throws {
        var result = try await fetch(page: 1)
        var collected = result.data
        while result.pagination.page < pageCount && result.pagination.hasNextPage {
            result = try await fetch(page: result.pagination.page + 1)
            collected += result.data
        }
        try Task.checkCancellation()
        notes = unique(collected)
        pagination = result.pagination
        hasLoaded = true
    }

    private func unique(_ values: [LanguageNote]) -> [LanguageNote] {
        var ids = Set<String>()
        return values.filter { ids.insert($0.id).inserted }
    }
}
