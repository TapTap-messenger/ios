# Uncomment the next line to define a global platform for your project
 platform :ios, '15.0'

target 'TapTap' do
  # Comment the next line if you don't want to use dynamic frameworks
  use_frameworks!

  # Pods for Vaporiana
	pod 'IQKeyboardManagerSwift'
  pod 'DropDown'
  pod 'CountryPickerView'
  pod 'SDWebImage'
  pod 'MBProgressHUD'
  pod 'SwiftMessages'
  pod 'Cosmos'
  pod 'Kingfisher', '~> 7.6.1'
  pod 'SkeletonView'
  #pod 'AgoraRtcEngine_iOS'
  pod 'SKPhotoBrowser'
  pod "collection-view-layouts/InstagramLayout"
  pod 'DSWaveformImage', '~> 6.1'
  pod 'OnlyPictures'
  pod 'SnapKit'
  pod 'GrowingTextView', '0.7.2'
  pod 'MercariQRScanner'
  pod 'Firebase/Crashlytics'
  pod 'web3swift'
  pod 'QCropper'
  pod 'IQAudioRecorderController'
  pod 'GoogleWebRTC'
  
end

post_install do | installer |
  
  installer.aggregate_targets.each do |target|
    target.xcconfigs.each do | variant, xcconfig|
      xcconfig_path = target.client_root + target.xcconfig_relative_path(variant)
      IO.write(xcconfig_path, IO.read(xcconfig_path).gsub("DT_TOOLCHAIN_DIR", "TOOLCHAIN_DIR"))
    end
  end
  
  installer.generated_projects.each do |project|
    project.targets.each do |target|
        target.build_configurations.each do |config|
            config.build_settings['CODE_SIGNING_ALLOWED'] = 'NO'
            config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
            config.build_settings['EXCLUDED_ARCHS[sdk=iphoneos*]'] = 'armv7 armv7s'
         end
    end
  end
  
  installer.pods_project.targets.each do | target |
    target.build_configurations.each do | config |
      if config.base_configuration_reference.is_a? Xcodeproj::Project::Object::PBXFileReference
        xcconfig_path = config.base_configuration_reference.real_path
        IO.write(xcconfig_path, IO.read(xcconfig_path).gsub("DT_TOOLCHAIN_DIR", "TOOLCHAIN_DIR"))
      end
    end
  end
  
end
