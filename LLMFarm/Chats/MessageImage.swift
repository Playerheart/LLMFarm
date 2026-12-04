import SwiftUI
import PhotosUI

struct MessageImage: View {

    var message: Message
    var maxWidth: CGFloat = 300
    var maxHeight: CGFloat = 300

    var body: some View {
        if let attachment = message.attachment,
           message.attachment_type == "img",
           let imgPath = get_path_by_short_name(attachment, dest: "cache/images") {
#if os(macOS)
            if let nsImg = NSImage(contentsOfFile: imgPath), nsImg.size.height > 0 {
                let w = min(maxWidth, nsImg.size.width * maxHeight / nsImg.size.height)
                Image(nsImage: nsImg)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: w, maxHeight: maxHeight)
            }
#elseif os(iOS)
            if let rawImg = UIImage(contentsOfFile: imgPath) {
                let fixedImg = rawImg.fixedOrientation
                let height = max(fixedImg.size.height, 1)
                let w = min(maxWidth, fixedImg.size.width * maxHeight / height)
                Image(uiImage: fixedImg)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: w, maxHeight: maxHeight)
            }
#endif
        }
    }
}
