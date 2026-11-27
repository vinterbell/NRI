package nri

BGRA_UNUSED :: u32(0)
ALL :: u32(0)
WHOLE_SIZE :: Dim_t(0)
REMAINING :: Dim_t(0)
EXTERNAL_QUEUE :: (^Queue)(uintptr(1))
HAS_BUFFER :: (^Buffer)(uintptr(1))
SWAPCHAIN_SEMAPHORE :: u64(0xffffffffffffffff)

GetSupportedDepthFormat :: proc(
	core: ^CoreInterface,
	device: ^Device,
	minBits: u32,
	stencil: bool,
) -> Format {
	if minBits <= 16 && !stencil {
		if .DEPTH_STENCIL_ATTACHMENT in
		   core.GetFormatSupport(device, .D16_UNORM) {return .D16_UNORM}
	}
	if minBits <= 24 {
		if .DEPTH_STENCIL_ATTACHMENT in
		   core.GetFormatSupport(device, .D24_UNORM_S8_UINT) {return .D24_UNORM_S8_UINT}
	}
	if minBits <= 32 && !stencil {
		if .DEPTH_STENCIL_ATTACHMENT in
		   core.GetFormatSupport(device, .D32_SFLOAT) {return .D32_SFLOAT}
	}
	if .DEPTH_STENCIL_ATTACHMENT in
	   core.GetFormatSupport(device, .D32_SFLOAT_S8_UINT) {return .D32_SFLOAT_S8_UINT}
	return .UNKNOWN
}

when ODIN_OS == .Windows {
	@(require) foreign import windows_dependencies {"system:d3d11.lib", "system:d3d12.lib", "system:dxgi.lib", "system:dxguid.lib", "system:user32.lib"}
} else when ODIN_OS == .Darwin {
	@(require) foreign import darwin_dependencies {"system:Metal.framework", "system:MetalKit.framework", "system:QuartzCore.framework", "system:CoreGraphics.framework", "system:Foundation.framework", "system:c++"}
}
