using UnityEngine;
using UnityEngine.Events;
using System.Collections;

public class DelayedEventTrigger : MonoBehaviour
{
    public float delay = 1.0f;
    public UnityEvent onDelayedAction;

    public void StartDelayedEvent()
    {
        StartCoroutine(WaitAndInvokeRoutine());
    }

    private IEnumerator WaitAndInvokeRoutine()
    {      
        yield return new WaitForSeconds(delay); 
        onDelayedAction?.Invoke();
    }
}