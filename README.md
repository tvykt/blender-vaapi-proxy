# blender-vaapi-proxy

### What is this, exactly?
This is a shell script for generating proxy files for Blender's built-in video editor on Linux using [ffmpeg's VA-API](https://trac.ffmpeg.org/wiki/Hardware/VAAPI) (hardware accelerated encoding) implementation.

### Why does this script even exists?
Blender does not use hardware acceleration when it comes to building proxy files - even though my video card is perfectly capable of creating them. Instead, it's all done through CPU encoding which - in my case - is slower, louder and worst of all, taxes the CPU to 100% across all threads which makes my PC pretty much unusable until the proxies are done.\
We can do better here.

### Things you need
* ffmpeg
* [a piece of hardware supporting VA-API](https://wiki.archlinux.org/title/Hardware_video_acceleration)

## How to use it
1. Clone this repository or just download `vaaproxy.sh`
2. Place the script in the directory with the media that you want to generate the proxies of (or create a permanent alias for this script in your shell)
3. Make sure the script has permission to be executed
4. Run the script and choose your preferred resolution percentage and encoding scheme.

In Blender:
1. Change the default Proxy Setup to `Manual` (Edit -> Preferences -> System -> Video Sequencer) - you only need to set it once
2. Navigate to the `Video Editing` tab
3. click on the `Preview` window area and press `N` which will open a previously hidden sidebar. There, click on the `View` side-tab thing and set the `Proxy Render Size` to the appropriate setting (it's set to 100% by default and doesn't change automatically)
4. Use the file manager on the left to navigate to the directory with your media and proxies, 
5. Select and drag all of your full-resolution video files to the timeline and make sure all of the strips on the timeline are selected (if they are not, click in the timeline area to bring it into focus and press `A`) 
6. On the right side, in the sidebar of the timeline , click on the `Proxy` side-tab thing
7. Click on `Set Selected Strip Proxies` button and tick the correct percentage checkbox 
8. IMPORTANT - Make sure that the `Overwrite` option is **not** checked and click `Set`
9. Save the project.

Congratulations! You can now start editing with your custom proxies.

## Some technical details
### Input formats
MKV, MOV, MP4, MTS - you can add more if you want by editing line 41


### Output
The script provides two encoding schemes:

1. **H264 I-frame only** encoding with the default qp value of 30. 

    This is the default and recommended mode for two reasons: 
    * A **frame-perfect synchronization** of the proxies with the source material on the timeline, crucial for precise editing. 
    * the smoothest scrubbing you can get from h264 format. It is also more performant since it's the cheapest kind of h264 to decode. 

    The only downside of this scheme are quite big file sizes, especially the lower you go with the qp parameter.

2. **H264 I+P -B** encoding with the default qp value of 22.

    When compared to the I-frame proxy created with the default settings, this encoding scheme has two advantages: 
    * Better image quality at much smaller file size
    * Faster encoding speed (at least in my experience)
    
    The downsides: due to the P frames, scrubbing is less smooth and the videos are slightly more expensive to decode.\
    \
    Also, while encoding with the `-rc constantqp` option seem to create proxies that do sync properly, before I found it, I could not make the I+P proxies synchronize exactly to the frame. Even now, I don't know why this option makes it work and how reliable it really is.

    In conclusion, I'd recommend this mode only if you have limited disk space. 

## Notes
* The script will generate proxies at chosen resolution percentage and quality for ALL detected video files within the source directory - but not subdirectories!
* If a source file contains any spaces in its name, this script won't process it properly. I'll probably fix this at some point but for now it's good enough for my needs.