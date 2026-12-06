/* global postMessage */
let detector;

self.onmessage = async ({ data }) => {
  const { frame, timestamp } = data;
  try {
    if (data.type === "start") {
      const { FilesetResolver, HandLandmarker } = await import("./mediapipe/vision_bundle.mjs");
      const base = new URL("./mediapipe/", self.location.href);
      const files = await FilesetResolver.forVisionTasks(base.href.slice(0, -1));
      detector = await HandLandmarker.createFromOptions(files, {
        baseOptions: { modelAssetPath: new URL("hand_landmarker.task", base).href, delegate: "CPU" },
        canvas: new OffscreenCanvas(320, 240),
        runningMode: "VIDEO",
        numHands: 2,
      });
      postMessage({ type: "ready" });
    } else {
      const { landmarks } = detector.detectForVideo(frame, timestamp);
      postMessage({ type: "result", landmarks, timestamp });
    }
  } catch (error) {
    postMessage({ type: "error", message: String(error) });
  } finally {
    frame?.close();
  }
};
