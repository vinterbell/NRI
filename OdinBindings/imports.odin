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