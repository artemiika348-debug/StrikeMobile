using UnityEngine;
using UnityEngine.EventSystems;

namespace StrikeMobile {
    public class MobileInput : MonoBehaviour {
        public Vector2 Move { get; private set; }
        public Vector2 LookDelta { get; private set; }
        public bool JumpPressed { get; private set; }
        public bool Crouch { get; private set; }
        public bool FireHeld { get; private set; }
        public bool ReloadPressed { get; private set; }
        int moveFinger = -1, lookFinger = -1;
        Vector2 moveOrigin, lookLast;
        public float joystickRadius = 90f;

        void Update() {
            LookDelta = Vector2.zero;
            if (Input.touchCount == 0) { Move = Vector2.zero; moveFinger = lookFinger = -1; return; }
            for (int i=0;i<Input.touchCount;i++) {
                Touch t=Input.GetTouch(i);
                if (t.phase==TouchPhase.Began) {
                    if (t.position.x < Screen.width*.42f && moveFinger==-1) { moveFinger=t.fingerId; moveOrigin=t.position; }
                    else if (t.position.x >= Screen.width*.42f && lookFinger==-1) { lookFinger=t.fingerId; lookLast=t.position; }
                }
                if (t.fingerId==moveFinger) {
                    Vector2 d=(t.position-moveOrigin)/joystickRadius;
                    Move=Vector2.ClampMagnitude(d,1);
                    if (t.phase==TouchPhase.Ended || t.phase==TouchPhase.Canceled) { moveFinger=-1; Move=Vector2.zero; }
                }
                if (t.fingerId==lookFinger) {
                    LookDelta=t.position-lookLast; lookLast=t.position;
                    if (t.phase==TouchPhase.Ended || t.phase==TouchPhase.Canceled) lookFinger=-1;
                }
            }
        }
        void LateUpdate(){ JumpPressed=false; ReloadPressed=false; }
        public void SetFire(bool value) => FireHeld=value;
        public void SetCrouch(bool value) => Crouch=value;
        public void PressJump() => JumpPressed=true;
        public void PressReload() => ReloadPressed=true;
    }
}
