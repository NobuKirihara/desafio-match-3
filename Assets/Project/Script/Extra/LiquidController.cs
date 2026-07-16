using UnityEngine;
using UnityEngine.UI;

public class LiquidController : MonoBehaviour
{
    [Range(0f, 1f)]
    public float fillAmount = 0.5f;
    private Image targetImage;
    private Material instancedMaterial;
    private static readonly int FillAmountID = Shader.PropertyToID("_LiquidFillAmount");

    void Start()
    {
        targetImage = GetComponent<Image>();
        targetImage.material = new Material(targetImage.material);
        instancedMaterial = targetImage.material;
    }

    void Update()
    {
        if (instancedMaterial != null)
        {
            instancedMaterial.SetFloat(FillAmountID, fillAmount);
        }
    }

    // Destroi material instanciado para evitar leak
    void OnDestroy()
    {
        if (instancedMaterial != null)
        {
            Destroy(instancedMaterial);
        }
    }
}