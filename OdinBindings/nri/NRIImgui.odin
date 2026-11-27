package nri

when ODIN_DEBUG {

when ODIN_OS == .Windows {
    foreign import lib "NRI_amd64d.lib"
} else when ODIN_OS == .Linux {
    when ODIN_ARCH == .amd64 {
        foreign import lib "libNRI_linux_amd64d.a"
    } else when ODIN_ARCH == .arm64 {
        foreign import lib "libNRI_linux_arm64d.a"
    }
} else when ODIN_OS == .Darwin {
    foreign import lib "libNRI_macosd.a"
}

} else {

when ODIN_OS == .Windows {
    foreign import lib "NRI_amd64.lib"
} else when ODIN_OS == .Linux {
    when ODIN_ARCH == .amd64 {
        foreign import lib "libNRI_linux_amd64.a"
    } else when ODIN_ARCH == .arm64 {
        foreign import lib "libNRI_linux_arm64.a"
    }
} else when ODIN_OS == .Darwin {
    foreign import lib "libNRI_macos.a"
}

}

IMGUI_H :: 1

ImDrawList    :: struct {}
ImTextureData :: struct {}
Imgui         :: struct {}

ImguiDesc :: struct {
	descriptorPoolSize: u32, // upper bound of textures used by Imgui for drawing across all threads: {number of queued frames} * {number of "CmdDrawImgui" calls} * (1 + {"drawList->AddImage*" calls})
}

CopyImguiDataDesc :: struct {
	drawLists:   ^^ImDrawList,    // ImDrawData::CmdLists.Data
	drawListNum: u32,             // ImDrawData::CmdLists.Size
	textures:    ^^ImTextureData, // ImDrawData::Textures->Data (same as "ImGui::GetPlatformIO().Textures.Data")
	textureNum:  u32,             // ImDrawData::Textures->Size (same as "ImGui::GetPlatformIO().Textures.Size")
}

DrawImguiDesc :: struct {
	displaySize:      Dim2_t, // ImDrawData::DisplaySize
	hdrScale:         f32,    // SDR intensity in HDR mode (1 by default)
	attachmentFormat: Format, // destination attachment (render target) format
	linearColor:      bool,   // apply de-gamma to vertex colors (needed for sRGB attachments and HDR)
}

// Read-only input for "CmdDrawImgui"
ImguiRenderData :: struct {
	imgui:             ^Imgui,       // producing instance
	drawCommands:      rawptr,       // in transient Streamer host data
	vertices:          BufferOffset, // in transient Streamer buffer
	indexBufferOffset: u64,          // in "vertices.buffer"
	drawCmdNum:        u32,
}

// Threadsafe: yes, if command buffers are externally synchronized and Streamer thread safety is enabled (or provided externally).
// Access to shared "ImTextureData" is internally synchronized.
ImguiInterface :: struct {
	CreateImgui:  proc "c" (device: ^Device, imguiDesc: ^ImguiDesc, imgui: ^^Imgui) -> Result,
	DestroyImgui: proc "c" (imgui: ^Imgui),

	// Command buffer
	// {
	// Copy
	CmdCopyImguiData: proc "c" (commandBuffer: ^CommandBuffer, streamer: ^Streamer, imgui: ^Imgui, copyImguiDataDesc: ^CopyImguiDataDesc, imguiRenderData: ^ImguiRenderData),

	// Draw (changes descriptor pool, pipeline layout and pipeline, barriers are externally controlled)
	CmdDrawImgui: proc "c" (commandBuffer: ^CommandBuffer, imguiRenderData: ^ImguiRenderData, drawImguiDesc: ^DrawImguiDesc),
}

