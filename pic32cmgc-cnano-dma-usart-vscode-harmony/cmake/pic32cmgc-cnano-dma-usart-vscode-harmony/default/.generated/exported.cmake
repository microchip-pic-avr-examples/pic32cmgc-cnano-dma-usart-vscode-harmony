set(DEPENDENT_MP_BIN2HEXpic32cmgc_cnano_dma_usart_vscode_harmony_default_bFhQMJ0I "c:/Program Files/Microchip/xc32/v6.00/bin/xc32-bin2hex.exe")
set(DEPENDENT_DEPENDENT_TARGET_ELFpic32cmgc_cnano_dma_usart_vscode_harmony_default_bFhQMJ0I ${CMAKE_CURRENT_LIST_DIR}/../../../../out/pic32cmgc-cnano-dma-usart-vscode-harmony/default.elf)
set(DEPENDENT_TARGET_DIRpic32cmgc_cnano_dma_usart_vscode_harmony_default_bFhQMJ0I ${CMAKE_CURRENT_LIST_DIR}/../../../../out/pic32cmgc-cnano-dma-usart-vscode-harmony)
set(DEPENDENT_BYPRODUCTSpic32cmgc_cnano_dma_usart_vscode_harmony_default_bFhQMJ0I ${DEPENDENT_TARGET_DIRpic32cmgc_cnano_dma_usart_vscode_harmony_default_bFhQMJ0I}/${sourceFileNamepic32cmgc_cnano_dma_usart_vscode_harmony_default_bFhQMJ0I}.c)
add_custom_command(
    OUTPUT ${DEPENDENT_TARGET_DIRpic32cmgc_cnano_dma_usart_vscode_harmony_default_bFhQMJ0I}/${sourceFileNamepic32cmgc_cnano_dma_usart_vscode_harmony_default_bFhQMJ0I}.c
    COMMAND ${DEPENDENT_MP_BIN2HEXpic32cmgc_cnano_dma_usart_vscode_harmony_default_bFhQMJ0I} --image ${DEPENDENT_DEPENDENT_TARGET_ELFpic32cmgc_cnano_dma_usart_vscode_harmony_default_bFhQMJ0I} --image-generated-c ${sourceFileNamepic32cmgc_cnano_dma_usart_vscode_harmony_default_bFhQMJ0I}.c --image-generated-h ${sourceFileNamepic32cmgc_cnano_dma_usart_vscode_harmony_default_bFhQMJ0I}.h --image-copy-mode ${modepic32cmgc_cnano_dma_usart_vscode_harmony_default_bFhQMJ0I} --image-offset ${addresspic32cmgc_cnano_dma_usart_vscode_harmony_default_bFhQMJ0I} 
    WORKING_DIRECTORY ${DEPENDENT_TARGET_DIRpic32cmgc_cnano_dma_usart_vscode_harmony_default_bFhQMJ0I}
    DEPENDS ${DEPENDENT_DEPENDENT_TARGET_ELFpic32cmgc_cnano_dma_usart_vscode_harmony_default_bFhQMJ0I})
add_custom_target(
    dependent_produced_source_artifactpic32cmgc_cnano_dma_usart_vscode_harmony_default_bFhQMJ0I 
    DEPENDS ${DEPENDENT_TARGET_DIRpic32cmgc_cnano_dma_usart_vscode_harmony_default_bFhQMJ0I}/${sourceFileNamepic32cmgc_cnano_dma_usart_vscode_harmony_default_bFhQMJ0I}.c
    )
