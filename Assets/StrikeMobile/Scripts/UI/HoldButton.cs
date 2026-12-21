using UnityEngine;
using UnityEngine.EventSystems;

namespace StrikeMobile {
    // Attach to a UI Button object to keep an action active between pointer-down and pointer-up.
    public class HoldButton : MonoBehaviour, IPointerDownHandler, IPointerUpHandler, IPointerExitHandler {
        public MobileInput input;
        public void OnPointerDown(PointerEventData eventData) { if(input) input.SetFire(true); }
        public void OnPointerUp(PointerEventData eventData) { if(input) input.SetFire(false); }
        public void OnPointerExit(PointerEventData eventData) { if(input) input.SetFire(false); }
        void OnDisable() { if(input) input.SetFire(false); }
    }
}
