#pragma once

// Copie automatique atomique de la planche + reprise au demarrage (sans std).
#define WIN32_LEAN_AND_MEAN
#include <windows.h>

#include "NkRef/NkRefBoard.h"
#include "NkRef/NkRefFile.h"
#include "NkRef/NkRefView.h"

namespace nkref {

struct RecoveryConfig {
    char  recoveryPath[MAX_PATH];
    char  tempPath[MAX_PATH];
    DWORD intervalMs;
    DWORD lastSaveTick;
    bool  dirty;
};

namespace detail {

inline void CopyStr(char* dst, DWORD dstSize, const char* src) {
    if (!dst || dstSize == 0) return;
    DWORD i = 0;
    if (src) {
        while (i + 1 < dstSize && src[i] != '\0') {
            dst[i] = src[i];
            ++i;
        }
    }
    dst[i] = '\0';
}

inline void AppendStr(char* dst, DWORD dstSize, const char* src) {
    if (!dst || dstSize == 0 || !src) return;
    DWORD len = 0;
    while (len < dstSize && dst[len] != '\0') ++len;
    DWORD i = 0;
    while (len + i + 1 < dstSize && src[i] != '\0') {
        dst[len + i] = src[i];
        ++i;
    }
    dst[len + i] = '\0';
}

inline bool FileExistsA(const char* path) {
    if (!path || path[0] == '\0') return false;
    DWORD attrs = GetFileAttributesA(path);
    return (attrs != INVALID_FILE_ATTRIBUTES) && ((attrs & FILE_ATTRIBUTE_DIRECTORY) == 0);
}

inline bool ReadAllBytesWin32(const char* path, NkVector<uint8>& outBytes) {
    outBytes.Clear();
    HANDLE hFile = CreateFileA(
        path,
        GENERIC_READ,
        FILE_SHARE_READ,
        nullptr,
        OPEN_EXISTING,
        FILE_ATTRIBUTE_NORMAL,
        nullptr
    );
    if (hFile == INVALID_HANDLE_VALUE) return false;

    LARGE_INTEGER fileSize{};
    if (!GetFileSizeEx(hFile, &fileSize) || fileSize.QuadPart <= 0) {
        CloseHandle(hFile);
        return false;
    }

    const usize total = static_cast<usize>(fileSize.QuadPart);
    outBytes.Resize(total);

    usize offset = 0;
    while (offset < total) {
        const usize remaining = total - offset;
        const DWORD chunk = static_cast<DWORD>(remaining > 65536u ? 65536u : remaining);
        DWORD read = 0;
        if (!ReadFile(hFile, outBytes.Data() + offset, chunk, &read, nullptr) || read == 0) {
            CloseHandle(hFile);
            outBytes.Clear();
            return false;
        }
        offset += static_cast<usize>(read);
    }

    CloseHandle(hFile);
    return true;
}

inline bool WriteAllBytesAtomic(const char* targetPath, const char* tempPath,
                                const uint8* data, DWORD size) {
    HANDLE hFile = CreateFileA(
        tempPath,
        GENERIC_WRITE,
        0,
        nullptr,
        CREATE_ALWAYS,
        FILE_ATTRIBUTE_NORMAL,
        nullptr
    );
    if (hFile == INVALID_HANDLE_VALUE) return false;

    DWORD totalWritten = 0;
    while (totalWritten < size) {
        DWORD written = 0;
        BOOL ok = WriteFile(hFile, data + totalWritten, size - totalWritten, &written, nullptr);
        if (!ok || written == 0) {
            CloseHandle(hFile);
            DeleteFileA(tempPath);
            return false;
        }
        totalWritten += written;
    }

    FlushFileBuffers(hFile);
    CloseHandle(hFile);

    if (!MoveFileExA(tempPath, targetPath, MOVEFILE_REPLACE_EXISTING | MOVEFILE_WRITE_THROUGH)) {
        DeleteFileA(tempPath);
        return false;
    }
    return true;
}

} // namespace detail

inline void RecoveryInit(RecoveryConfig& cfg, DWORD intervalMs = 250) {
    cfg.recoveryPath[0] = '\0';
    cfg.tempPath[0]     = '\0';
    cfg.intervalMs      = intervalMs;
    cfg.lastSaveTick  = GetTickCount();
    cfg.dirty         = false;

    char envBuf[MAX_PATH];
    DWORD n = GetEnvironmentVariableA("NKREF_RECOVERY_PATH", envBuf, MAX_PATH);
    if (n > 0 && n < MAX_PATH) {
        detail::CopyStr(cfg.recoveryPath, MAX_PATH, envBuf);
    } else {
        detail::CopyStr(cfg.recoveryPath, MAX_PATH, "Build\\recovery.nkref");
    }

    detail::CopyStr(cfg.tempPath, MAX_PATH, cfg.recoveryPath);
    detail::AppendStr(cfg.tempPath, MAX_PATH, ".tmp");
}

// A appeler au demarrage : restaure la copie automatique si presente.
inline bool RecoveryRestoreIfPresent(RecoveryConfig& cfg,
                                     NkVector<NkRefLoadedItem>& outItems,
                                     NkVector<NkRefStroke>& outStrokes,
                                     NkRefView& outView,
                                     bool& outShowGrid,
                                     bool& outPaperFormat) {
    if (!detail::FileExistsA(cfg.recoveryPath)) {
        return false;
    }

    NkVector<uint8> raw;
    if (!detail::ReadAllBytesWin32(cfg.recoveryPath, raw)) {
        return false;
    }

    if (!NkRefDeserialize(raw.Data(), raw.Size(),
                          outItems, outStrokes, outView, outShowGrid, outPaperFormat)) {
        return false;
    }

    cfg.dirty        = false;
    cfg.lastSaveTick = GetTickCount();
    return true;
}

inline void RecoveryMarkDirty(RecoveryConfig& cfg) {
    cfg.dirty = true;
}

// Copie automatique periodique / atomique.
inline bool RecoveryTick(RecoveryConfig& cfg,
                         const NkRefBoard& board, 
                         const NkRefFileImage *images,
                         const NkRefView& view,
                         bool darkTheme,
                         bool showGrid,
                         bool force = false) {
    if (!cfg.dirty && !force) return false;

    const DWORD now = GetTickCount();
    if (!force && (now - cfg.lastSaveTick) < cfg.intervalMs) {
        return false;
    }

    NkVector<uint8> buffer;
    NkRefSerialize(buffer, board,images, view, darkTheme, showGrid);

    if (buffer.Size() == 0) {
        return false;
    }

    if (!detail::WriteAllBytesAtomic(cfg.recoveryPath, cfg.tempPath,
                                     buffer.Data(), static_cast<DWORD>(buffer.Size()))) {
        return false;
    }

    cfg.lastSaveTick = now;
    cfg.dirty        = false;
    return true;
}

inline void RecoveryClear(RecoveryConfig& cfg) {
    if (detail::FileExistsA(cfg.tempPath)) {
        DeleteFileA(cfg.tempPath);
    }
    if (detail::FileExistsA(cfg.recoveryPath)) {
        DeleteFileA(cfg.recoveryPath);
    }
    cfg.dirty = false;
}

} // namespace nkref
