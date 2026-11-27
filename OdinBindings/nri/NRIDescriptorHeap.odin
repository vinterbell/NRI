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

DESCRIPTOR_HEAP_H :: 1

DescriptorHeap :: struct {} // layout-free directly indexed descriptor heap

// At least one capacity must be non-zero
DescriptorHeapDesc :: struct {
	resourceDescriptorNum: u32, // 0 - no resource heap
	samplerDescriptorNum:  u32, // 0 - no sampler heap
}

WriteResourceDescriptorsDesc :: struct {
	resource:        ^Descriptor, // any descriptor except "MUTABLE", "INPUT_ATTACHMENT" and "SAMPLER"
	descriptorIndex: u32,
}

WriteSamplerDescriptorsDesc :: struct {
	sampler:         ^Descriptor, // must be a SAMPLER
	descriptorIndex: u32,
}

// Threadsafe: yes, except writes to overlapping descriptor indices require external synchronization
DescriptorHeapInterface :: struct {
	// Create
	CreateDescriptorHeap: proc "c" (device: ^Device, descriptorHeapDesc: ^DescriptorHeapDesc, descriptorHeap: ^^DescriptorHeap) -> Result,

	// Destroy
	DestroyDescriptorHeap: proc "c" (descriptorHeap: ^DescriptorHeap),

	// Updates (on HOST)
	// GPU-side updates are not supported because D3D12 has no equivalent functionality
	WriteResourceDescriptors: proc "c" (descriptorHeap: ^DescriptorHeap, writeDescs: ^WriteResourceDescriptorsDesc, writeDescNum: u32) -> Result,
	WriteSamplerDescriptors:  proc "c" (descriptorHeap: ^DescriptorHeap, writeDescs: ^WriteSamplerDescriptorsDesc, writeDescNum: u32) -> Result,

	// Command buffer
	// {
	CmdSetDescriptorHeap: proc "c" (commandBuffer: ^CommandBuffer, descriptorHeap: ^DescriptorHeap),
}

