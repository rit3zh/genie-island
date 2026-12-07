Pod::Spec.new do |s|
  s.name           = 'IslandSwitcher'
  s.version        = '1.0.0'
  s.summary        = 'Carousel and app switcher that morphs pages into the Dynamic Island'
  s.description    = 'Native view that dissolves dismissed pages into the Dynamic Island'
  s.author         = ''
  s.homepage       = 'https://docs.expo.dev/modules/'
  s.platforms      = {
    :ios => '16.4'
  }
  s.source         = { git: '' }
  s.static_framework = true
  s.swift_version  = '5.9'

  s.dependency 'ExpoModulesCore'

  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
  }

  s.source_files = "**/*.{h,m,mm,swift,hpp,cpp}"
  s.exclude_files = "Shaders/**/*.h"
  s.frameworks = 'Metal'

  s.resource_bundles = {
    'IslandSwitcherShaders' => ['Shaders/**/*.metal']
  }
end
